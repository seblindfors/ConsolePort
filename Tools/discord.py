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
# commands add Send Messages, Send Messages in Threads and Manage Threads.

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


def call(method, path, params=None, body=None, _retries=5):
    url = API + path
    if params:
        url += "?" + urllib.parse.urlencode({k: v for k, v in params.items() if v is not None})
    data = None
    headers = {
        "Authorization": "Bot " + token(),
        "User-Agent": "DiscordBot (" + UNIT + ", 1.0)",
    }
    if body is not None:
        data = json.dumps(body).encode("utf-8")
        headers["Content-Type"] = "application/json"
    request = urllib.request.Request(url, data=data, method=method, headers=headers)
    try:
        with urllib.request.urlopen(request, timeout=30) as response:
            text = response.read()
            return json.loads(text) if text else None
    except urllib.error.HTTPError as error:
        if error.code == 429 and _retries:
            payload = json.load(error)
            time.sleep(float(payload.get("retry_after", 1)) + 0.1)
            return call(method, path, params, body, _retries - 1)
        detail = error.read().decode("utf-8", "replace")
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


def resolve_channel(value):
    value = aliases().get(value, value)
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

    p = sub.add_parser("sync")
    p.add_argument("--forum", required=True)
    p.add_argument("--repo")
    p.add_argument("--dry", action="store_true")
    p.set_defaults(func=cmd_sync)

    args = parser.parse_args()
    args.func(args)


if __name__ == "__main__":
    main()
