#!/usr/bin/env python3
# Read Discord channels through a bot token, mirror forum posts to
# GitHub issues, and close the loop when issues close.
#
#   python3 Tools/discord.py guilds                          servers the bot is in
#   python3 Tools/discord.py channels [guild]                channels with ids, grouped by category
#   python3 Tools/discord.py tags <forum>                    tags a forum offers
#   python3 Tools/discord.py threads <channel> [--archived]  threads and forum posts in a channel
#   python3 Tools/discord.py read <channel> [--limit 50] [--since 2026-11-30] [--match re]
#   python3 Tools/discord.py read <channel> --before <message id>   older page
#
#   python3 Tools/discord.py post <channel> "text"           send a message
#   python3 Tools/discord.py tag <thread> Resolved [...]     add forum tags
#   python3 Tools/discord.py archive <thread>                archive a thread
#   python3 Tools/discord.py mirror <thread> [--dry]         open a GitHub issue from a forum post
#   python3 Tools/discord.py mirror <thread> --issue N       attach the post to an existing issue
#   python3 Tools/discord.py resolve <thread> --issue N      post the close, tag Resolved, archive
#   python3 Tools/discord.py sync --forum <forum> [--dry]    mirror threads tagged Tracked, resolve closed issues
#
#   python3 Tools/discord.py merge <target> <source> [--dry]      replay the source into the target, delete the source
#   python3 Tools/discord.py redirect <target> <source> [--dry]   tag the source's users in the target, delete the source
#   python3 Tools/discord.py move <post> <forum> [--tag T] [--dry] recreate the post in another forum, delete the original
#
# <channel>, <thread>, <forum> and <guild> are an id, a name, or an alias
# from ~/.config/discord/aliases.json ({"bugs": "123456789"}). The token
# is read from DISCORD_BOT_TOKEN or ~/.config/discord/token. GitHub goes
# through gh; the repo is GITHUB_REPOSITORY or the current checkout.
# Messages print oldest first; attachments and embeds follow the message
# they belong to.
#
# A GitHub issue link posted in a thread before it is tagged Tracked makes
# the mirror attach the post to that issue instead of opening a new one;
# Discord thread links in the thread are listed on the issue as related.
#
# Bot setup: discord.com/developers, Bot tab, enable Message Content
# Intent. Reading needs View Channels and Read Message History; the write
# commands add Send Messages, Send Messages in Threads and Manage Threads;
# merge and move replay through a webhook, so they add Manage Webhooks and
# Attach Files. Replayed messages keep the author's name and avatar, a
# GitHub issue tracking the source thread gets a comment with the new link.

import argparse
import datetime
import json
import os
import re
import subprocess
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

API = "https://discord.com/api/v10"
CONFIG = Path.home() / ".config" / "discord"
PAGE = 100
UNIT = "cp-discord-reader"

TEXT_TYPES = {0, 5, 10, 11, 12, 15, 16}
THREAD_TYPES = {10, 11, 12}
CATEGORY = 4
FORUM_TYPES = {15, 16}

TRACK_TAG = "Tracked"
RESOLVED_TAG = "Resolved"
ISSUE_LABEL = "discord"
TEXT_ATTACHMENT = re.compile(r"\.(txt|lua|log|md)$", re.I)
TEXT_ATTACHMENT_LIMIT = 60000
ISSUE_BODY_LIMIT = 60000


# ---------------------------------------------------------------
# API
# ---------------------------------------------------------------
def token():
    value = os.environ.get("DISCORD_BOT_TOKEN")
    if not value:
        path = CONFIG / "token"
        if path.is_file():
            value = path.read_text().strip()
    if not value:
        sys.exit("no token: set DISCORD_BOT_TOKEN or write " + str(CONFIG / "token"))
    return value


class HTTPFailure(Exception):
    def __init__(self, code, detail):
        super().__init__("HTTP %d: %s" % (code, detail))
        self.code = code


def call(method, path, params=None, body=None, _retries=5, data=None, content_type=None, raise_on=()):
    url = API + path
    if params:
        url += "?" + urllib.parse.urlencode({k: v for k, v in params.items() if v is not None})
    headers = {
        "Authorization": "Bot " + token(),
        "User-Agent": "DiscordBot (" + UNIT + ", 1.0)",
    }
    if body is not None:
        data = json.dumps(body).encode("utf-8")
        content_type = "application/json"
    if content_type:
        headers["Content-Type"] = content_type
    request = urllib.request.Request(url, data=data, method=method, headers=headers)
    try:
        with urllib.request.urlopen(request, timeout=60) as response:
            text = response.read()
            return json.loads(text) if text else None
    except urllib.error.HTTPError as error:
        if error.code == 429 and _retries:
            payload = json.load(error)
            time.sleep(float(payload.get("retry_after", 1)) + 0.1)
            return call(method, path, params, body, _retries - 1, data, content_type, raise_on)
        detail = error.read().decode("utf-8", "replace")
        if error.code in raise_on:
            raise HTTPFailure(error.code, detail[:300])
        sys.exit("HTTP %d on %s %s: %s" % (error.code, method, path, detail[:300]))


def get(path, params=None):
    return call("GET", path, params)


def fetch_text(url, limit=TEXT_ATTACHMENT_LIMIT):
    request = urllib.request.Request(url, headers={"User-Agent": UNIT})
    try:
        with urllib.request.urlopen(request, timeout=30) as response:
            return response.read(limit + 1).decode("utf-8", "replace")
    except (urllib.error.URLError, OSError):
        return None


# ---------------------------------------------------------------
# Resolution
# ---------------------------------------------------------------
def aliases():
    path = CONFIG / "aliases.json"
    if path.is_file():
        return json.loads(path.read_text())
    return {}


def is_id(value):
    return re.fullmatch(r"\d{15,22}", value) is not None


def guilds():
    return get("/users/@me/guilds")


def guild_channels(guild_id):
    return get("/guilds/%s/channels" % guild_id)


def resolve_guild(value):
    rows = guilds()
    if value is None:
        if len(rows) == 1:
            return rows[0]
        sys.exit("bot is in %d servers, name one: %s" % (len(rows), ", ".join(g["name"] for g in rows)))
    value = aliases().get(value, value)
    for row in rows:
        if row["id"] == value or row["name"].lower() == value.lower():
            return row
    sys.exit("no server named " + value)


LINK = re.compile(r"discord(?:app)?\.com/channels/\d+/(\d+)(?:/(\d+))?")


def resolve_channel(value):
    value = aliases().get(value, value)
    link = LINK.search(value)
    if link:
        value = link.group(2) or link.group(1)
    if is_id(value):
        return get("/channels/%s" % value)
    wanted = value.lstrip("#").lower()
    for guild in guilds():
        for channel in guild_channels(guild["id"]):
            if channel.get("name", "").lower() == wanted and channel["type"] in TEXT_TYPES:
                return channel
    sys.exit("no channel named " + value)


def thread_link(thread):
    return "https://discord.com/channels/%s/%s" % (thread["guild_id"], thread["id"])


def forum_of(thread):
    if thread["type"] not in THREAD_TYPES:
        sys.exit("%s is not a thread" % thread.get("name", thread["id"]))
    return get("/channels/%s" % thread["parent_id"])


def tag_ids(forum, names):
    available = {t["name"].lower(): t["id"] for t in forum.get("available_tags", [])}
    ids = []
    for name in names:
        if name.lower() not in available:
            sys.exit("forum #%s has no tag %s" % (forum["name"], name))
        ids.append(available[name.lower()])
    return ids


def has_tag(thread, forum, name):
    wanted = {t["id"] for t in forum.get("available_tags", []) if t["name"].lower() == name.lower()}
    return any(t in wanted for t in thread.get("applied_tags", []))


# ---------------------------------------------------------------
# Formatting
# ---------------------------------------------------------------
def moment_of(message):
    return datetime.datetime.fromisoformat(message["timestamp"].replace("Z", "+00:00"))


def stamp(iso):
    moment = datetime.datetime.fromisoformat(iso.replace("Z", "+00:00"))
    return moment.astimezone().strftime("%Y-%m-%d %H:%M")


def author(message):
    user = message.get("author", {})
    return user.get("global_name") or user.get("username", "?")


def format_message(message, authors):
    lines = []
    reply = ""
    reference = message.get("referenced_message")
    if reference:
        reply = " (re %s)" % author(reference)
    elif message.get("message_reference"):
        reply = " (re %s)" % authors.get(message["message_reference"].get("message_id"), "?")
    head = "%s %s%s:" % (stamp(message["timestamp"]), author(message), reply)
    content = message.get("content", "")
    if content:
        body = content.split("\n")
        lines.append(head + " " + body[0])
        lines.extend("    " + line for line in body[1:])
    else:
        lines.append(head)
    for attachment in message.get("attachments", []):
        lines.append("    [%s] %s" % (attachment.get("filename", "file"), attachment.get("url", "")))
    for embed in message.get("embeds", []):
        title = embed.get("title") or embed.get("url") or ""
        if title:
            lines.append("    {%s}" % title)
        description = embed.get("description")
        if description:
            lines.extend("    " + line for line in description.split("\n")[:12])
    return lines


def collect(channel_id, limit, since=None, before=None):
    collected = []
    while len(collected) < limit:
        want = min(PAGE, limit - len(collected))
        page = get("/channels/%s/messages" % channel_id, {"limit": want, "before": before})
        if not page:
            break
        stop = False
        for message in page:
            if since and moment_of(message) < since:
                stop = True
                break
            collected.append(message)
        if stop or len(page) < want:
            break
        before = page[-1]["id"]
    collected.reverse()
    return collected


# ---------------------------------------------------------------
# GitHub
# ---------------------------------------------------------------
def gh(*args, input_text=None):
    result = subprocess.run(["gh", *args], capture_output=True, text=True, input=input_text)
    if result.returncode != 0:
        sys.exit("gh %s failed: %s" % (" ".join(args[:3]), result.stderr.strip()[:300]))
    return result.stdout


def repo_name(override=None):
    if override:
        return override
    if os.environ.get("GITHUB_REPOSITORY"):
        return os.environ["GITHUB_REPOSITORY"]
    return gh("repo", "view", "--json", "nameWithOwner", "-q", ".nameWithOwner").strip()


def find_issue(repo, thread_id):
    rows = json.loads(gh("issue", "list", "-R", repo, "--state", "all", "--label", ISSUE_LABEL,
                         "--search", thread_id, "--json", "number,url,state,closedAt", "--limit", "5"))
    return rows[0] if rows else None


def ensure_label(repo):
    labels = json.loads(gh("label", "list", "-R", repo, "--json", "name", "--limit", "200"))
    if not any(l["name"] == ISSUE_LABEL for l in labels):
        gh("label", "create", "-R", repo, ISSUE_LABEL, "--color", "5865F2", "--description", "Mirrored from the Discord bug reports forum")


def closing_comment(repo, number):
    issue = json.loads(gh("issue", "view", "-R", repo, str(number), "--json", "comments,closedAt,title"))
    closed_at = issue.get("closedAt")
    comments = issue.get("comments", [])
    if closed_at:
        closed = datetime.datetime.fromisoformat(closed_at.replace("Z", "+00:00"))
        window = closed - datetime.timedelta(minutes=10)
        for comment in reversed(comments):
            created = datetime.datetime.fromisoformat(comment["createdAt"].replace("Z", "+00:00"))
            if window <= created <= closed + datetime.timedelta(minutes=1):
                return comment["body"]
    return None


# ---------------------------------------------------------------
# Mirror
# ---------------------------------------------------------------
def issue_text(thread, messages):
    first = messages[0] if messages else {}
    reporter = author(first) if first else "?"
    reporter_id = first.get("author", {}).get("id")
    lines = [
        "Reported by %s on Discord: %s" % (reporter, thread_link(thread)),
        "",
    ]

    def render(message):
        out = []
        content = message.get("content", "").strip()
        if content:
            out.append(content)
        for attachment in message.get("attachments", []):
            name = attachment.get("filename", "file")
            url = attachment.get("url", "")
            if TEXT_ATTACHMENT.search(name):
                text = fetch_text(url)
                if text:
                    clipped = text[:TEXT_ATTACHMENT_LIMIT]
                    out.append("`%s`:\n```\n%s\n```" % (name, clipped.rstrip()))
                    continue
            out.append("[%s](%s)" % (name, url))
        return "\n\n".join(out)

    lines.append(render(first))
    follow = [m for m in messages[1:] if m.get("author", {}).get("id") == reporter_id and (m.get("content") or m.get("attachments"))]
    if follow:
        lines.append("")
        lines.append("Follow-ups by the reporter:")
        for message in follow:
            lines.append("")
            lines.append("_%s_" % stamp(message["timestamp"]))
            lines.append(render(message))
    related = related_threads(thread, messages)
    if related:
        lines.append("")
        lines.append("Related Discord threads:")
        lines.extend("- " + link for link in related)
    body = "\n".join(lines)
    if len(body) > ISSUE_BODY_LIMIT:
        body = body[:ISSUE_BODY_LIMIT] + "\n\n(trimmed)"
    return thread["name"], body


ISSUE_LINK = re.compile(r"https://github\.com/([\w.-]+/[\w.-]+)/issues/(\d+)")
THREAD_LINK = re.compile(r"https://discord\.com/channels/\d+/(\d+)")


def linked_issue(repo, thread, messages):
    for message in messages:
        if message.get("author", {}).get("bot"):
            continue
        for found_repo, number in ISSUE_LINK.findall(message.get("content", "")):
            if found_repo.lower() == repo.lower():
                return int(number)
    return None


def related_threads(thread, messages):
    links = []
    for message in messages:
        if message.get("author", {}).get("bot"):
            continue
        for thread_id in THREAD_LINK.findall(message.get("content", "")):
            link = "https://discord.com/channels/%s/%s" % (thread["guild_id"], thread_id)
            if thread_id != thread["id"] and link not in links:
                links.append(link)
    return links


def mirror_thread(thread, repo, dry, attach_to=None):
    existing = find_issue(repo, thread["id"])
    if existing:
        print("%s already tracked as %s" % (thread["name"], existing["url"]))
        return existing
    messages = collect(thread["id"], 50)
    title, body = issue_text(thread, messages)
    number = attach_to or linked_issue(repo, thread, messages)
    if dry:
        if number:
            print("would attach to #%d: %s\n%s\n" % (number, title, body[:1500]))
        else:
            print("would open: %s\n%s\n" % (title, body[:1500]))
        return None
    ensure_label(repo)
    if number:
        gh("issue", "comment", "-R", repo, str(number), "--body-file", "-", input_text=body)
        gh("issue", "edit", "-R", repo, str(number), "--add-label", ISSUE_LABEL)
        url = json.loads(gh("issue", "view", "-R", repo, str(number), "--json", "url"))["url"]
    else:
        url = gh("issue", "create", "-R", repo, "--title", title, "--label", ISSUE_LABEL, "--body-file", "-", input_text=body).strip()
    call("POST", "/channels/%s/messages" % thread["id"], body={
        "content": "Tracked on GitHub: %s" % url,
        "allowed_mentions": {"parse": []},
    })
    print("%s %s for %s" % ("attached" if number else "opened", url, thread["name"]))
    return {"url": url, "state": "OPEN"}


def resolve_thread(thread, forum, repo, number, dry, text=None):
    issue = json.loads(gh("issue", "view", "-R", repo, str(number), "--json", "url,state"))
    comment = text or closing_comment(repo, number)
    content = "Resolved on GitHub: %s" % issue["url"]
    if comment:
        content += "\n\n" + comment[:1800]
    if dry:
        print("would resolve %s with:\n%s\n" % (thread["name"], content))
        return
    call("POST", "/channels/%s/messages" % thread["id"], body={
        "content": content,
        "allowed_mentions": {"parse": []},
    })
    tracked, resolved = tag_ids(forum, [TRACK_TAG, RESOLVED_TAG])
    tags = [t for t in thread.get("applied_tags", []) if t == tracked] + [resolved]
    call("PATCH", "/channels/%s" % thread["id"], body={"applied_tags": tags, "archived": True})
    print("resolved %s with #%s" % (thread["name"], number))


def forum_threads(forum, archived_pages=1):
    rows = []
    active = get("/guilds/%s/threads/active" % forum["guild_id"])
    rows.extend(t for t in active.get("threads", []) if t.get("parent_id") == forum["id"])
    before = None
    for _ in range(archived_pages):
        page = get("/channels/%s/threads/archived/public" % forum["id"], {"before": before, "limit": PAGE})
        rows.extend(page.get("threads", []))
        if not page.get("has_more") or not page.get("threads"):
            break
        before = page["threads"][-1]["thread_metadata"]["archive_timestamp"]
    return rows


# ---------------------------------------------------------------
# Weaving: merge, redirect and move forum posts. Messages are replayed
# through a webhook so they keep the original author's name and avatar.
# ---------------------------------------------------------------
WEBHOOK_NAME = "Thread Weaver"
REPLAY_PAUSE = 0.8
FILE_LIMIT = 8 * 1024 * 1024
MESSAGE_LIMIT = 2000
MENTION = re.compile(r"<@!?(\d+)>")
NO_MENTIONS = {"parse": []}
COLOR_MERGE, COLOR_REDIRECT, COLOR_MOVE, COLOR_STAMP = 0x3498DB, 0xE67E22, 0x2ECC71, 0x979C9F


def all_messages(channel_id):
    messages, after = [], "0"
    while True:
        page = get("/channels/%s/messages" % channel_id, {"limit": PAGE, "after": after})
        if not page:
            break
        page.sort(key=lambda m: int(m["id"]))
        messages.extend(page)
        after = page[-1]["id"]
        if len(page) < PAGE:
            break
    return messages


def webhook_for(forum):
    for hook in get("/channels/%s/webhooks" % forum["id"]):
        if hook.get("name") == WEBHOOK_NAME and hook.get("token"):
            return hook
    return call("POST", "/channels/%s/webhooks" % forum["id"], body={"name": WEBHOOK_NAME})


def multipart(payload, files):
    boundary = "----cp-discord-%d" % int(time.time() * 1000)
    parts = []
    parts.append(("--%s\r\nContent-Disposition: form-data; name=\"payload_json\"\r\n"
                  "Content-Type: application/json\r\n\r\n" % boundary).encode() + json.dumps(payload).encode() + b"\r\n")
    for index, (name, data) in enumerate(files):
        parts.append(("--%s\r\nContent-Disposition: form-data; name=\"files[%d]\"; filename=\"%s\"\r\n"
                      "Content-Type: application/octet-stream\r\n\r\n" % (boundary, index, name.replace('"', ''))).encode()
                     + data + b"\r\n")
    parts.append(("--%s--\r\n" % boundary).encode())
    return b"".join(parts), "multipart/form-data; boundary=" + boundary


def execute_webhook(hook, thread_id, payload, files=()):
    path = "/webhooks/%s/%s" % (hook["id"], hook["token"])
    params = {"thread_id": thread_id, "wait": "true"}
    if files:
        data, content_type = multipart(payload, files)
        return call("POST", path, params, data=data, content_type=content_type, raise_on=(413, 400))
    return call("POST", path, params, body=payload)


def download(url):
    request = urllib.request.Request(url, headers={"User-Agent": "DiscordBot (" + UNIT + ", 1.0)"})
    with urllib.request.urlopen(request, timeout=60) as response:
        return response.read()


class Names:
    def __init__(self, guild_id):
        self.guild_id = guild_id
        self.cache = {}

    def of(self, user):
        if user["id"] not in self.cache:
            nick = None
            try:
                member = call("GET", "/guilds/%s/members/%s" % (self.guild_id, user["id"]), raise_on=(404, 403))
                nick = member.get("nick")
            except HTTPFailure:
                pass
            self.cache[user["id"]] = nick or user.get("global_name") or user.get("username", "?")
        return self.cache[user["id"]]


def avatar_of(user):
    if user.get("avatar"):
        return "https://cdn.discordapp.com/avatars/%s/%s.png" % (user["id"], user["avatar"])
    return None


def split_message(text, limit=MESSAGE_LIMIT):
    chunks = []
    while len(text) > limit:
        cut = text.rfind("\n", 0, limit)
        if cut <= 0:
            cut = limit
        chunks.append(text[:cut])
        text = text[cut:].lstrip("\n")
    chunks.append(text)
    return chunks


def attachment_links(message):
    return " ".join("[%s](%s)" % (a.get("filename", "file"), a.get("url", "")) for a in message.get("attachments", []))


def prefetch(messages):
    """Download every attachment before anything is written, so a failed
    download aborts the operation while the source still exists."""
    fetched = {}
    for message in messages:
        files, total = [], 0
        for attachment in message.get("attachments", []):
            name, size = attachment.get("filename", "file"), attachment.get("size", 0)
            if total + size > FILE_LIMIT:
                sys.exit("attachments of message %s exceed %d bytes, merge by hand" % (message["id"], FILE_LIMIT))
            for attempt in (1, 2):
                try:
                    files.append((name, download(attachment["url"])))
                    break
                except (urllib.error.URLError, OSError) as error:
                    if attempt == 2:
                        sys.exit("could not download %s from message %s: %s" % (name, message["id"], error))
                    time.sleep(2)
            total += size
        fetched[message["id"]] = files
    return fetched


def replay_message(hook, thread_id, message, names, files):
    content = message.get("content") or ""
    embeds = [e for e in message.get("embeds", []) if e.get("type", "rich") == "rich"]
    posted = moment_of(message)
    if datetime.datetime.now(datetime.timezone.utc) - posted > datetime.timedelta(days=1):
        embeds.append({"description": "Originally posted <t:%d:f>" % int(posted.timestamp()), "color": COLOR_STAMP})
    base = {
        "username": names.of(message["author"]),
        "avatar_url": avatar_of(message["author"]),
        "allowed_mentions": NO_MENTIONS,
    }
    chunks = split_message(content) if content else [""]
    for index, chunk in enumerate(chunks):
        last = index == len(chunks) - 1
        payload = dict(base, content=chunk, embeds=embeds[:10] if last else [])
        if last and files:
            try:
                execute_webhook(hook, thread_id, payload, files)
            except HTTPFailure:
                payload["content"] = (chunk + "\n" + attachment_links(message)).strip()
                execute_webhook(hook, thread_id, payload)
        else:
            execute_webhook(hook, thread_id, payload)
        time.sleep(REPLAY_PAUSE)


def participants(messages):
    ids = {}
    for message in messages:
        if not message.get("author", {}).get("bot"):
            ids.setdefault(message["author"]["id"], None)
        for uid in MENTION.findall(message.get("content") or ""):
            ids.setdefault(uid, None)
    return list(ids)


def new_participants(source_messages, target_messages):
    present = set(participants(target_messages))
    present.update(m["author"]["id"] for m in target_messages)
    return [uid for uid in participants(source_messages) if uid not in present]


def mention_line(ids):
    return " ".join("<@%s>" % uid for uid in ids)


def post_header(thread_id, text, color, ids):
    call("POST", "/channels/%s/messages" % thread_id, body={
        "content": mention_line(ids) or "",
        "embeds": [{"description": text, "color": color}],
        "allowed_mentions": {"users": ids[:100]},
    })


def lock_thread(thread):
    call("PATCH", "/channels/%s" % thread["id"], body={"archived": False, "locked": True})


def delete_thread(thread):
    try:
        call("DELETE", "/channels/%s" % thread["id"], raise_on=(403,))
        return True
    except HTTPFailure:
        print("could not delete %s, remove it by hand" % thread_link(thread))
        return False


def forum_post(value):
    thread = resolve_channel(value)
    forum = forum_of(thread)
    if forum.get("type") not in FORUM_TYPES:
        sys.exit("%s is not a forum post" % thread.get("name", thread["id"]))
    return thread, forum


def note_issue(repo, source, target, verb):
    try:
        issue = find_issue(repo, source["id"])
    except SystemExit:
        return
    if issue:
        gh("issue", "comment", "-R", repo, str(issue["number"]), "--body",
           "Discord thread %s %s %s." % (thread_link(source), verb, thread_link(target)))
        print("noted on #%s" % issue["number"])


def merge_threads(target, source, repo, dry):
    if target["id"] == source["id"]:
        sys.exit("cannot merge a post into itself")
    forum = forum_of(target)
    messages = all_messages(source["id"])
    if not messages:
        sys.exit("source post has no messages")
    with_files = sum(1 for m in messages if m.get("attachments"))
    files = prefetch(messages)
    if dry:
        print("would merge %d message(s), %d with attachments, from %s into %s and delete the source"
              % (len(messages), with_files, source["name"], target["name"]))
        return
    lock_thread(source)
    hook = webhook_for(forum)
    names = Names(forum["guild_id"])
    ids = new_participants(messages, all_messages(target["id"]))
    post_header(target["id"], "**Merged from: %s**" % source["name"], COLOR_MERGE, ids)
    time.sleep(REPLAY_PAUSE)
    for index, message in enumerate(messages, 1):
        replay_message(hook, target["id"], message, names, files[message["id"]])
        if index % 10 == 0:
            print("  %d/%d" % (index, len(messages)))
    note_issue(repo, source, target, "merged into")
    delete_thread(source)
    print("merged %d message(s) from %s into %s" % (len(messages), source["name"], target["name"]))


def redirect_thread(target, source, repo, dry):
    if target["id"] == source["id"]:
        sys.exit("cannot redirect a post into itself")
    ids = new_participants(all_messages(source["id"]), all_messages(target["id"]))
    if dry:
        print("would tag %d user(s) from %s into %s and delete the source" % (len(ids), source["name"], target["name"]))
        return
    post_header(target["id"], "**Redirected from: %s**\nA duplicate post was closed and its participants have been tagged here."
                % source["name"], COLOR_REDIRECT, ids)
    note_issue(repo, source, target, "redirected to")
    delete_thread(source)
    print("redirected %s into %s" % (source["name"], target["name"]))


def move_thread(source, destination, tag_name, repo, dry):
    if destination.get("type") not in FORUM_TYPES:
        sys.exit("%s is not a forum" % destination.get("name", destination["id"]))
    if source.get("parent_id") == destination["id"]:
        sys.exit("the post is already in that forum")
    source_forum = forum_of(source)
    available = {t["name"].lower(): t["id"] for t in destination.get("available_tags", [])}
    tags = []
    if tag_name:
        if tag_name.lower() not in available:
            sys.exit("forum #%s has no tag %s" % (destination["name"], tag_name))
        tags.append(available[tag_name.lower()])
    source_tags = {t["id"]: t["name"].lower() for t in source_forum.get("available_tags", [])}
    for tag_id in source.get("applied_tags", []):
        name = source_tags.get(tag_id)
        if name in available and available[name] not in tags:
            tags.append(available[name])
    messages = all_messages(source["id"])
    if not messages:
        sys.exit("source post has no messages")
    files = prefetch(messages)
    if dry:
        print("would move %d message(s) from %s to #%s with tags %s and delete the source"
              % (len(messages), source["name"], destination["name"], tags[:5]))
        return
    lock_thread(source)
    hook = webhook_for(destination)
    names = Names(destination["guild_id"])
    ids = participants(messages)
    created = call("POST", "/channels/%s/threads" % destination["id"], body={
        "name": source["name"],
        "applied_tags": tags[:5],
        "message": {
            "content": mention_line(ids) or "​",
            "embeds": [{"description": "**Moved from: #%s**" % source_forum["name"], "color": COLOR_MOVE}],
            "allowed_mentions": {"users": ids[:100]},
        },
    })
    for index, message in enumerate(messages, 1):
        replay_message(hook, created["id"], message, names, files[message["id"]])
        if index % 10 == 0:
            print("  %d/%d" % (index, len(messages)))
    note_issue(repo, source, created, "moved to")
    delete_thread(source)
    print("moved %s to #%s as %s" % (source["name"], destination["name"], thread_link(created)))


# ---------------------------------------------------------------
# Commands
# ---------------------------------------------------------------
def cmd_guilds(_):
    for guild in guilds():
        print("%s  %s" % (guild["id"], guild["name"]))


def cmd_channels(args):
    guild = resolve_guild(args.guild)
    channels = guild_channels(guild["id"])
    categories = {c["id"]: c["name"] for c in channels if c["type"] == CATEGORY}
    rows = sorted(
        (c for c in channels if c["type"] in TEXT_TYPES),
        key=lambda c: (categories.get(c.get("parent_id"), ""), c.get("position", 0)),
    )
    current = None
    for channel in rows:
        category = categories.get(channel.get("parent_id"), "")
        if category != current:
            current = category
            print("== " + (category or "(no category)"))
        kind = "forum" if channel["type"] in FORUM_TYPES else "text"
        print("%s  #%s  %s" % (channel["id"], channel["name"], kind))


def cmd_tags(args):
    forum = resolve_channel(args.forum)
    for tag in forum.get("available_tags", []):
        print("%s  %s%s" % (tag["id"], tag["name"], "  (moderators)" if tag.get("moderated") else ""))


def cmd_threads(args):
    channel = resolve_channel(args.channel)
    rows = forum_threads(channel, archived_pages=10 if args.archived else 0)
    names = {t["id"]: t["name"] for t in channel.get("available_tags", [])}
    rows.sort(key=lambda t: t.get("thread_metadata", {}).get("archive_timestamp") or t.get("id"), reverse=True)
    for thread in rows:
        meta = thread.get("thread_metadata", {})
        state = "archived" if meta.get("archived") else "active"
        tags = ",".join(names.get(t, "?") for t in thread.get("applied_tags", []))
        print("%s  %s  %s  %s msgs  %s" % (thread["id"], state, thread["name"], thread.get("message_count", "?"), tags))


def cmd_read(args):
    channel = resolve_channel(args.channel)
    since = None
    if args.since:
        since = datetime.datetime.fromisoformat(args.since)
        if since.tzinfo is None:
            since = since.astimezone()
    pattern = re.compile(args.match, re.I) if args.match else None
    collected = collect(channel["id"], args.limit, since, args.before)
    authors = {m["id"]: author(m) for m in collected}
    if args.json:
        print(json.dumps(collected, indent=1))
        return
    shown = 0
    for message in collected:
        if pattern and not pattern.search(message.get("content", "")):
            continue
        print("\n".join(format_message(message, authors)))
        shown += 1
    print("-- %d of %d messages in #%s" % (shown, len(collected), channel.get("name", channel["id"])), file=sys.stderr)


def cmd_post(args):
    channel = resolve_channel(args.channel)
    message = call("POST", "/channels/%s/messages" % channel["id"], body={
        "content": args.text,
        "allowed_mentions": {"parse": []},
    })
    print("posted %s in #%s" % (message["id"], channel.get("name", channel["id"])))


def cmd_tag(args):
    thread = resolve_channel(args.thread)
    forum = forum_of(thread)
    current = [] if args.replace else thread.get("applied_tags", [])
    tags = list(dict.fromkeys(current + tag_ids(forum, args.tags)))[:5]
    archived = thread.get("thread_metadata", {}).get("archived", False)
    call("PATCH", "/channels/%s" % thread["id"], body={"applied_tags": tags, "archived": False})
    if archived:
        call("PATCH", "/channels/%s" % thread["id"], body={"archived": True})
    print("tagged %s: %s" % (thread["name"], ", ".join(args.tags)))


def cmd_archive(args):
    thread = resolve_channel(args.thread)
    call("PATCH", "/channels/%s" % thread["id"], body={"archived": True})
    print("archived " + thread["name"])


def cmd_mirror(args):
    thread = resolve_channel(args.thread)
    forum_of(thread)
    mirror_thread(thread, repo_name(args.repo), args.dry, args.issue)


def cmd_resolve(args):
    thread = resolve_channel(args.thread)
    forum = forum_of(thread)
    resolve_thread(thread, forum, repo_name(args.repo), args.issue, args.dry, args.comment)


def cmd_merge(args):
    target, _ = forum_post(args.target)
    source, _ = forum_post(args.source)
    merge_threads(target, source, repo_name(args.repo), args.dry)


def cmd_redirect(args):
    target, _ = forum_post(args.target)
    source, _ = forum_post(args.source)
    redirect_thread(target, source, repo_name(args.repo), args.dry)


def cmd_move(args):
    source, _ = forum_post(args.post)
    move_thread(source, resolve_channel(args.forum), args.tag, repo_name(args.repo), args.dry)


def cmd_sync(args):
    forum = resolve_channel(args.forum)
    repo = repo_name(args.repo)
    for thread in forum_threads(forum, archived_pages=2):
        archived = thread.get("thread_metadata", {}).get("archived")
        tracked = has_tag(thread, forum, TRACK_TAG)
        resolved = has_tag(thread, forum, RESOLVED_TAG)
        issue = find_issue(repo, thread["id"]) if (tracked or not archived) else None
        if tracked and not issue and not archived:
            mirror_thread(thread, repo, args.dry)
        elif issue and issue["state"] == "CLOSED" and not resolved:
            resolve_thread(thread, forum, repo, issue["number"], args.dry)


# ---------------------------------------------------------------
def main():
    parser = argparse.ArgumentParser(description="Read Discord channels and mirror forum posts to GitHub issues.")
    sub = parser.add_subparsers(dest="command", required=True)

    sub.add_parser("guilds").set_defaults(func=cmd_guilds)

    p = sub.add_parser("channels")
    p.add_argument("guild", nargs="?")
    p.set_defaults(func=cmd_channels)

    p = sub.add_parser("tags")
    p.add_argument("forum")
    p.set_defaults(func=cmd_tags)

    p = sub.add_parser("threads")
    p.add_argument("channel")
    p.add_argument("--archived", action="store_true", help="include archived threads")
    p.set_defaults(func=cmd_threads)

    p = sub.add_parser("read")
    p.add_argument("channel")
    p.add_argument("--limit", type=int, default=50, help="newest N messages, default 50")
    p.add_argument("--since", help="ISO date, stop at older messages")
    p.add_argument("--match", help="regex on message content")
    p.add_argument("--before", help="message id, page older than this")
    p.add_argument("--json", action="store_true", help="raw message objects")
    p.set_defaults(func=cmd_read)

    p = sub.add_parser("post")
    p.add_argument("channel")
    p.add_argument("text")
    p.set_defaults(func=cmd_post)

    p = sub.add_parser("tag")
    p.add_argument("thread")
    p.add_argument("tags", nargs="+")
    p.add_argument("--replace", action="store_true", help="set exactly these tags")
    p.set_defaults(func=cmd_tag)

    p = sub.add_parser("archive")
    p.add_argument("thread")
    p.set_defaults(func=cmd_archive)

    p = sub.add_parser("mirror")
    p.add_argument("thread")
    p.add_argument("--issue", type=int, help="attach to this issue instead of opening one")
    p.add_argument("--repo")
    p.add_argument("--dry", action="store_true", help="print the issue instead of opening it")
    p.set_defaults(func=cmd_mirror)

    p = sub.add_parser("resolve")
    p.add_argument("thread")
    p.add_argument("--issue", type=int, required=True)
    p.add_argument("--comment", help="text to post instead of the issue's closing comment")
    p.add_argument("--repo")
    p.add_argument("--dry", action="store_true")
    p.set_defaults(func=cmd_resolve)

    p = sub.add_parser("merge")
    p.add_argument("target", help="post that stays")
    p.add_argument("source", help="post whose messages are replayed, then deleted")
    p.add_argument("--repo")
    p.add_argument("--dry", action="store_true")
    p.set_defaults(func=cmd_merge)

    p = sub.add_parser("redirect")
    p.add_argument("target", help="post to tag the users into")
    p.add_argument("source", help="duplicate post, deleted without replay")
    p.add_argument("--repo")
    p.add_argument("--dry", action="store_true")
    p.set_defaults(func=cmd_redirect)

    p = sub.add_parser("move")
    p.add_argument("post")
    p.add_argument("forum", help="destination forum")
    p.add_argument("--tag", help="tag to apply in the destination")
    p.add_argument("--repo")
    p.add_argument("--dry", action="store_true")
    p.set_defaults(func=cmd_move)

    p = sub.add_parser("sync")
    p.add_argument("--forum", required=True)
    p.add_argument("--repo")
    p.add_argument("--dry", action="store_true")
    p.set_defaults(func=cmd_sync)

    args = parser.parse_args()
    args.func(args)


if __name__ == "__main__":
    main()
