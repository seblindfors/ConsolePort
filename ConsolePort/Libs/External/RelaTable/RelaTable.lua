----------------------------------------------------------------
-- RelaTable (╯°□°）╯︵ ┻━┻
----------------------------------------------------------------
--
-- Author:  Sebastian Lindfors (Munk / MunkDev)
-- Website: https://github.com/seblindfors/RelaTable
-- Licence: GPL version 2 (General Public License)

local Lib = LibStub:NewLibrary('RelaTable', 6)
if not Lib then return end

local compare, copy, map, mapt, merge, spairs, unravel;
local assert, select, type = assert, select, type;
local tonumber, tostring, strsplit = tonumber, tostring, strsplit;
local next, ipairs, pairs, sort = next, ipairs, pairs, sort;
local getmetatable, setmetatable, rawget, rawset = getmetatable, setmetatable, rawget, rawset;

----------------------------------------------------------------
-- Database handler
----------------------------------------------------------------
local Database = {};

local function __call(self, ...)
    local func = select('#', ...) > 1 and self.Set or self.Get;
    return func(self, ...)
end

local function __cd(dir, idx, nxt, ...)
    if not nxt then
        return dir, tonumber(idx) or idx;
    end
    dir = dir[tonumber(idx) or idx];
    if (dir == nil) then return end
    return __cd(dir, nxt, ...)
end

-- Public
function Database:Set(path, value)
    local repo, var = __cd(self, strsplit('/', path))
    if repo and var then
        repo[var] = value;
        self:TriggerEvent(path, value)
        return true;
    end
end

function Database:Get(path)
    local repo, var = __cd(self, strsplit('/', path))
    if repo and var then
        local value = repo[var];
        if (value == nil) then
            return self:GetDefault(var)
        end
        return value;
    end
end

function Database:GetDefault(var)
    return self.default[var];
end

function Database:Save(path, ref, raw)
    _G[ref] = raw and rawget(self, path) or self:Get(path)
end

function Database:Load(path, src, raw)
    if raw then
        return rawset(self, path, _G[src])
    end
    return self:Set(path, _G[src])
end

function Database:Register(name, obj, raw)
    if not raw then
        assert(not rawget(self, name), 'Object already exists.')
    end
    rawset(self, name, obj)
    return obj;
end

function Database:Default(tbl)
    rawset(self, 'default', tbl)
    return tbl;
end

function Database:Copy(path)
    return copy(self:Get(path))
end

function Database:For(path, alphabetical)
    local repo = self:Get(path)
    assert(type(repo) == 'table', 'Path to database entry is invalid: ' .. tostring(path))
    if #repo > 0 then
        return ipairs(repo)
    elseif alphabetical then
        return spairs(repo)
    end
    return pairs(repo)
end

-- Callback handling proxy
function Database:RegisterCallback(...)
    return self.callbacks:RegisterCallback(...)
end

function Database:UnregisterCallback(...)
    return self.callbacks:UnregisterCallback(...)
end

function Database:RegisterCallbacks(...)
    local callback, owner = ...;
    for i = 3, select('#', ...) do
        self.callbacks:RegisterCallback(select(i, ...), callback, owner)
    end
end

function Database:RegisterSafeCallback(...)
    return self.callbacks:RegisterSafeCallback(...)
end

function Database:RegisterSafeCallbacks(...)
    local callback, owner = ...;
    for i = 3, select('#', ...) do
        self.callbacks:RegisterSafeCallback(select(i, ...), callback, owner)
    end
end

function Database:TriggerEvent(...)
    return self.callbacks:TriggerEvent(...)
end

function Database:RunSafe(...)
    return self.callbacks.safeCallback(...)
end

-- Independent operations on one receiver, such as editing separate bindings.
function Database:RunSafeKey(key, func, ...)
    assert(key ~= nil, 'Deferred operation requires a key')
    return self.callbacks:RunSafeKey(key, func, ...)
end

function Database:Signal(...)
    return GenerateClosure(self.TriggerEvent, self, ...)
end

----------------------------------------------------------------
-- Callback handler
----------------------------------------------------------------
local Callbacks = CreateFromMixins(CallbackRegistryMixin)

function Callbacks:OnLoad()
    CallbackRegistryMixin.OnLoad(self)
    self:SetUndefinedEventsAllowed(true)
    self:RegisterEvent('PLAYER_REGEN_ENABLED')
    self:SetScript('OnEvent', self.OnSafeMode)
    self.runSafeClosures = {};
    self.safeRegistrations = {};
    self.safeCallback    = function(func, ...)
        local receiver = ...
        local kind = type(receiver)
        local key = (kind == 'table' or kind == 'userdata') and receiver or func
        return self:RunSafeKey(key, func, ...)
    end;
end

function Callbacks:RemoveSafeCall(job)
    local before, after = job.before, job.after
    if before then before.after = after else self.safeFirst = after end
    if after then after.before = before else self.safeLast = before end
    job.before, job.after = nil, nil
    local entries = self.runSafeClosures[job.func]
    entries[job.key] = nil
    if not next(entries) then self.runSafeClosures[job.func] = nil end
end

function Callbacks:RunSafeKey(key, func, ...)
    local entries = self.runSafeClosures[func]
    local job = entries and entries[key]
    if not InCombatLockdown() then
        if job then self:RemoveSafeCall(job) end
        return func(...)
    end

    -- A replacement takes the position of the most recent request.
    if not job or job ~= self.safeLast then
        if job then self:RemoveSafeCall(job) end
        job = job or {key = key, func = func}
        entries = entries or {}
        self.runSafeClosures[func] = entries
        entries[key] = job
        job.before = self.safeLast
        if self.safeLast then self.safeLast.after = job else self.safeFirst = job end
        self.safeLast = job
    end
    job.args, job.n = {...}, select('#', ...)
end

function Callbacks:OnSafeMode()
    if not self.safeFirst or self.drainingSafeCalls then return end
    self.drainingSafeCalls = true
    while self.safeFirst and not InCombatLockdown() do
        local job = self.safeFirst
        self:RemoveSafeCall(job)
        xpcall(function() job.func(unpack(job.args, 1, job.n)) end, geterrorhandler())
    end
    self.drainingSafeCalls = nil
end

function Callbacks:RegisterSafeCallback(event, func, owner, ...)
    local function dispatch(registeredOwner, ...)
        if owner ~= nil then
            return self:RunSafeKey(dispatch, func, registeredOwner, ...)
        end
        return self:RunSafeKey(dispatch, func, ...)
    end
    local registeredOwner = owner
    if registeredOwner == nil then registeredOwner = func end
    self:RegisterCallback(event, dispatch, registeredOwner, ...)
    local registrations = self.safeRegistrations[event] or {}
    self.safeRegistrations[event] = registrations
    registrations[registeredOwner] = {key = dispatch, func = func}
    return registeredOwner
end

function Callbacks:UnregisterCallback(event, owner)
    local registrations = self.safeRegistrations[event]
    local registration = registrations and registrations[owner]
    if registration then
        local entries = self.runSafeClosures[registration.func]
        local job = entries and entries[registration.key]
        if job then self:RemoveSafeCall(job) end
        registrations[owner] = nil
        if not next(registrations) then self.safeRegistrations[event] = nil end
    end
    return CallbackRegistryMixin.UnregisterCallback(self, event, owner)
end

----------------------------------------------------------------
-- Table utilities
----------------------------------------------------------------
function compare(t1, t2)
    if t1 == t2 then
        return true;
    elseif (t1 and not t2) or (t2 and not t1) then
        return false;
    end
    if type(t1) ~= 'table' then
        return false;
    end
    local mt1, mt2 = getmetatable(t1), getmetatable(t2)
    if not compare(mt1,mt2) then
        return false;
    end
    for k1, v1 in pairs(t1) do
        local v2 = t2[k1]
        if not compare(v1,v2) then
            return false;
        end
    end
    for k2, v2 in pairs(t2) do
        local v1 = t1[k2]
        if not compare(v1,v2) then
            return false;
        end
    end
    return true;
end

function copy(src, shm)
    if type(src) ~= 'table' then
        return src;
    end
    local t, mt = {}, getmetatable(src)
    for key, value in next, src, nil do
        t[copy(key, shm)] = copy(value, shm)
    end
    if shm then
        return setmetatable(t, mt)
    end
    return setmetatable(t, copy(mt, shm))
end

function map(f, v, ...)
    if (v ~= nil) then
        return f(v), map(f, ...)
    end
end

function mapt(f, t)
    for k, v in pairs(t) do
        t[k] = f(v)
    end
end

function merge(t1, t2, ...)
    if (type(t2) == 'table') then
        for k, v in pairs(t2) do
            if (type(v) == 'table') and (type(t1[k] or false) == 'table') then
                merge(t1[k], t2[k])
            else
                t1[k] = v;
            end
        end
        return merge(t1, ...)
    end
    return t1;
end

local function ksort(t, k1, k2)
    if tonumber(k1) and tonumber(k2) then
        return k1 < k2;
    end
    return tostring(k1) < tostring(k2)
end

function spairs(t, order)
    local i, keys, sorter, k = 0, {unravel(t)}, order or ksort;
    sort(keys, function(a,b) return sorter(t, a, b) end)
    return function()
        i = i + 1;
        k = keys[i];
        if k then
            return k, t[k];
        end
    end
end

function unravel(t, i)
    local k = next(t, i)
    if k ~= nil then
        return k, unravel(t, k)
    end
end

local TableUtils = setmetatable({
    compare = compare;
    copy    = copy;
    map     = map;
    mapt    = mapt;
    merge   = merge;
    spairs  = spairs;
    unravel = unravel;
}, { __index = table })


----------------------------------------------------------------
-- Lib
----------------------------------------------------------------
setmetatable(Lib, {
    __newindex = nop;
    __call = function(self, id, db)
        if id then
            local dbHandle = rawget(self, id)
            if dbHandle then
                return dbHandle;
            end
            rawset(self, id, db)
        end

        local callbackHandle = Mixin(CreateFrame('Frame'), Callbacks)
        callbackHandle:OnLoad()

        db.default = db;

        return setmetatable(db, {
            __call = __call;
            __index = setmetatable(CopyTable(Database), {
                __index = {
                    table = copy(TableUtils);
                    callbacks = callbackHandle;
                };
            });
        })
    end;
})
