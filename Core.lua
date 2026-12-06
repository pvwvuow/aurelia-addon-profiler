local ADDON, ns = ...
local K = ns.K
ns.title = "Addon Profiler"

local DEFAULTS = {
  v = 1,
  profiles = {},
  ui = { pos = {} },
  opt = { sort = "mem", allChars = false, auto = false, hideLibs = false, minimap = { angle = 235, hide = false } },
}

-- the addon API moved into C_AddOns on Retail; older clients still have the globals
local A = C_AddOns or {}
local API = {
  num = A.GetNumAddOns or GetNumAddOns,
  info = A.GetAddOnInfo or GetAddOnInfo,
  loaded = A.IsAddOnLoaded or IsAddOnLoaded,
  enable = A.EnableAddOn or EnableAddOn,
  disable = A.DisableAddOn or DisableAddOn,
  meta = A.GetAddOnMetadata or GetAddOnMetadata,
  lod = A.IsAddOnLoadOnDemand or IsAddOnLoadOnDemand,
  save = A.SaveAddOns or SaveAddOns,
}
local MemUsage = A.GetAddOnMemoryUsage or GetAddOnMemoryUsage
local UpdateMem = A.UpdateAddOnMemoryUsage or UpdateAddOnMemoryUsage
local GetCV = (C_CVar and C_CVar.GetCVar) or GetCVar
local SetCV = (C_CVar and C_CVar.SetCVar) or SetCVar
local Profiler = C_AddOnProfiler
local Metric = Enum and Enum.AddOnProfilerMetric

local REASONS = {
  DISABLED = "disabled", DEP_DISABLED = "needs a disabled addon", DEP_MISSING = "needs a missing addon",
  MISSING = "missing", INCOMPATIBLE = "out of date", INTERFACE_VERSION = "out of date", CORRUPT = "corrupt",
  BANNED = "banned by the game", DEMAND_LOADED = "loads on demand", INSECURE = "insecure",
}

function ns.Meta(name, field)
  if not API.meta then return nil end
  local ok, v = pcall(API.meta, name, field)
  if ok then return v end
end

local function Enabled(name)
  local char = UnitName("player")
  local st
  if A.GetAddOnEnableState then
    st = A.GetAddOnEnableState(name, char)
  elseif GetAddOnEnableState then
    st = GetAddOnEnableState(char, name)
  end
  if type(st) == "boolean" then return st end
  return (tonumber(st) or 0) > 0
end

function ns.CpuMode()
  if Profiler and Profiler.GetAddOnMetric and Metric and Metric.RecentAverageTime then
    local on = true
    if Profiler.IsEnabled then
      local ok, v = pcall(Profiler.IsEnabled)
      on = ok and v and true or false
    end
    if on then return "profiler" end
  end
  if GetCV and GetCV("scriptProfile") == "1" and GetAddOnCPUUsage then return "legacy" end
  return nil
end

function ns.CanLegacyProfile()
  return not (Profiler and Profiler.GetAddOnMetric) and GetAddOnCPUUsage ~= nil and GetCV ~= nil and GetCV("scriptProfile") ~= nil
end

function ns.ToggleLegacyProfile()
  if not ns.CanLegacyProfile() then return end
  local on = GetCV("scriptProfile") == "1"
  SetCV("scriptProfile", on and "0" or "1")
  K.Confirm((on and "CPU profiling is now off." or "CPU profiling is now on. It makes the game a little slower, so turn it off when you are done.")
    .. " Reload the interface now?", ReloadUI)
end

local function Cpu(name, mode)
  if mode == "profiler" then
    local ok, v = pcall(Profiler.GetAddOnMetric, name, Metric.RecentAverageTime)
    if ok and type(v) == "number" and not K.Secret(v) then return v end
  elseif mode == "legacy" then
    local ok, v = pcall(GetAddOnCPUUsage, name)
    if ok and type(v) == "number" then return v end
  end
  return nil
end

-- the game raises an error when the memory of a secure Blizzard addon is asked for
local function Mem(name)
  if not MemUsage then return nil end
  local ok, v = pcall(MemUsage, name)
  if ok and type(v) == "number" and not K.Secret(v) then return v end
  return nil
end

local function IsLib(name, title)
  local n = name:lower()
  return n:find("^lib") ~= nil or n:find("^!") ~= nil or n:find("^ace3") ~= nil
    or (title ~= nil and title:lower():find("library") ~= nil)
end

function ns.Collect(withUsage)
  local list = {}
  local mode = ns.CpuMode()
  if withUsage and not InCombatLockdown() then
    if UpdateMem then pcall(UpdateMem) end
    if mode == "legacy" and UpdateAddOnCPUUsage then pcall(UpdateAddOnCPUUsage) end
  end
  for i = 1, (API.num and API.num() or 0) do
    local name, title, notes, loadable, reason = API.info(i)
    if type(name) == "string" then
      local e = { i = i, name = name, notes = notes, loadable = loadable, reason = reason }
      e.title = (type(title) == "string" and title ~= "") and title or name
      e.plain = K.Plain(e.title)
      e.lower = (e.plain .. " " .. name):lower()
      e.loaded = API.loaded and API.loaded(name) and true or false
      e.enabled = Enabled(name)
      e.lod = API.lod and API.lod(name) and true or false
      e.lib = IsLib(name, e.plain)
      e.mem = e.loaded and Mem(name) or nil
      e.cpu = e.loaded and Cpu(name, mode) or nil
      list[#list + 1] = e
    end
  end
  ns.mode = mode
  return list
end

-- Some clients give "" instead of nil as the load reason of a loadable addon.
function ns.State(e)
  local reason = e.reason
  if reason == "" then reason = nil end
  if e.loaded and not e.enabled then return "off after reload", "fff2a659" end
  if e.loaded then return "loaded", "ff80d080" end
  if e.enabled and e.lod then return "loads on demand", "ffa0a0a0" end
  if e.enabled and (reason == nil or reason == "DISABLED") then return "on after reload", "fff2a659" end
  if not e.enabled then return "disabled", "ff808080" end
  return REASONS[reason] or tostring(reason):lower(), "fff26659"
end

function ns.Sort(list, by)
  table.sort(list, function(a, b)
    if by == "name" then return a.lower < b.lower end
    if a.loaded ~= b.loaded then return a.loaded end
    if by == "cpu" then
      local ca, cb = a.cpu or -1, b.cpu or -1
      if ca ~= cb then return ca > cb end
    else
      local ma, mb = a.mem or -1, b.mem or -1
      if ma ~= mb then return ma > mb end
    end
    return a.lower < b.lower
  end)
  return list
end

function ns.FmtMem(kb)
  if not kb then return "-" end
  if kb >= 1024 then return format("%.2f MB", kb / 1024) end
  return format("%.0f KB", kb)
end

function ns.FmtCpu(v)
  if not v then return "-" end
  if ns.mode == "profiler" then return format("%.2f ms", v) end
  if v >= 1000 then return format("%.1f s", v / 1000) end
  return format("%.0f ms", v)
end

function ns.SetEnabled(name, on)
  if name == ADDON and not on then return false end
  local char = (not ns.db.opt.allChars) and UnitName("player") or nil
  if on then API.enable(name, char) else API.disable(name, char) end
  if API.save then pcall(API.save) end
  ns.pending = true
  return true
end

function ns.Overlaps(list)
  local byName = {}
  for _, e in ipairs(list) do byName[e.name:lower()] = e end
  local out = {}
  for _, g in ipairs(ns.GROUPS) do
    local found = {}
    for _, n in ipairs(g[2]) do
      local e = byName[n:lower()]
      if e and e.loaded and e.enabled then found[#found + 1] = e end
    end
    if #found >= 2 then out[#out + 1] = { name = g[1], addons = found } end
  end
  return out
end

function ns.SaveProfile(name)
  name = strtrim(name or "")
  if name == "" then return false end
  local set, n = {}, 0
  for _, e in ipairs(ns.Collect(false)) do
    if e.enabled then
      set[e.name] = true
      n = n + 1
    end
  end
  ns.db.profiles[name] = { set = set, saved = time(), count = n }
  return true
end

function ns.ApplyProfile(name)
  local p = ns.db.profiles[name]
  if not p then return nil end
  local changed = 0
  for _, e in ipairs(ns.Collect(false)) do
    local want = (p.set[e.name] or e.name == ADDON) and true or false
    if want ~= e.enabled then
      ns.SetEnabled(e.name, want)
      changed = changed + 1
    end
  end
  return changed
end

function ns.LoadProfile(name)
  local changed = ns.ApplyProfile(name)
  if not changed then
    K.Print("no profile called " .. tostring(name))
    return
  end
  if changed == 0 then
    K.Print("profile " .. name .. ": nothing to change")
    return
  end
  K.Confirm(format("Profile %s: %d addons changed. Reload the interface now?", name, changed), ReloadUI)
end

function ns.DeleteProfile(name)
  ns.db.profiles[name] = nil
end

function ns.ProfileNames()
  local t = {}
  for n in pairs(ns.db.profiles) do t[#t + 1] = n end
  table.sort(t)
  return t
end

local f = CreateFrame("Frame")
f:SetScript("OnEvent", function(self, ev, a1)
  if ev == "ADDON_LOADED" then
    if a1 ~= ADDON then return end
    AureliaProfilerDB = K.Defaults(AureliaProfilerDB, DEFAULTS)
    ns.db = AureliaProfilerDB
    self:UnregisterEvent("ADDON_LOADED")
  elseif ev == "PLAYER_LOGIN" then
    if ns.CreateMinimap then ns.CreateMinimap() end
  end
end)
f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("PLAYER_LOGIN")

SLASH_AURELIAPROFILER1 = "/aprof"
SLASH_AURELIAPROFILER2 = "/addonprofiler"
SlashCmdList.AURELIAPROFILER = function(msg)
  if not ns.db then return end
  msg = strtrim(msg or "")
  local cmd, rest = msg:match("^(%S*)%s*(.-)$")
  cmd = (cmd or ""):lower()
  if cmd == "" then
    ns.Toggle()
  elseif cmd == "save" then
    if ns.SaveProfile(rest) then K.Print("profile saved: " .. rest) else K.Print("/aprof save <name>") end
  elseif cmd == "load" then
    ns.LoadProfile(rest)
  elseif cmd == "reload" then
    ReloadUI()
  elseif cmd == "cpu" then
    if ns.CanLegacyProfile() then ns.ToggleLegacyProfile() else K.Print("this client measures CPU by itself, nothing to turn on") end
  elseif cmd == "minimap" then
    ns.db.opt.minimap.hide = not ns.db.opt.minimap.hide
    if ns.UpdateMinimap then ns.UpdateMinimap() end
  else
    K.Print("/aprof  open the window")
    K.Print("/aprof save <name>  save which addons are on as a profile")
    K.Print("/aprof load <name>  switch to a profile (asks to reload)")
    K.Print("/aprof cpu  CPU profiling on/off (Classic clients)")
    K.Print("/aprof minimap  minimap button on/off")
  end
end

function AureliaProfiler_OnAddonCompartmentClick()
  if ns.Toggle then ns.Toggle() end
end
