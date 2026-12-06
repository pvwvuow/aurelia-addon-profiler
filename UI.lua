local ADDON, ns = ...
local K = ns.K
local C = K.C

local win, tabs, search, summary, list, ovList, profList, profName, hdr, cpuBtn, ticker
local page = 1
local pages = {}

local function Header(parent, cols, y)
  local h = CreateFrame("Frame", nil, parent)
  h:SetPoint("TOPLEFT", parent, "TOPLEFT", 12, y)
  h:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -24, y)
  h:SetHeight(16)
  for _, c in ipairs(cols) do
    local t = K.Text(h, 11, C.dim, c[4] or "LEFT")
    t:SetPoint("LEFT", h, "LEFT", c[2], 0)
    t:SetWidth(c[3])
    t:SetText(c[1])
  end
  return h
end

local function AddonTip(self)
  local e = self.e
  if not e then return end
  GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
  GameTooltip:SetText(e.title)
  if e.notes and e.notes ~= "" then GameTooltip:AddLine(e.notes, 0.9, 0.9, 0.9, true) end
  local v, a = ns.Meta(e.name, "Version"), ns.Meta(e.name, "Author")
  if v then GameTooltip:AddLine("Version " .. tostring(v), 0.7, 0.7, 0.7) end
  if a then GameTooltip:AddLine("By " .. tostring(a), 0.7, 0.7, 0.7) end
  GameTooltip:AddLine("Folder: " .. e.name, 0.6, 0.6, 0.6)
  if e.name == ADDON then GameTooltip:AddLine("This addon cannot turn itself off.", 0.9, 0.6, 0.4) end
  GameTooltip:Show()
end

local function MakeAddonRow(parent)
  local r = K.Row(parent)
  r.box = CreateFrame("Button", nil, r)
  r.box:SetSize(14, 14)
  r.box:SetPoint("LEFT", r, "LEFT", 6, 0)
  K.Fill(r.box, C.panel)
  K.Border(r.box, C.line)
  r.mark = K.Tex(r.box, "ARTWORK", C.gold)
  r.mark:SetPoint("TOPLEFT", r.box, "TOPLEFT", 3, -3)
  r.mark:SetPoint("BOTTOMRIGHT", r.box, "BOTTOMRIGHT", -3, 3)
  r.title = K.Text(r, 12)
  r.title:SetPoint("LEFT", r, "LEFT", 26, 0)
  r.title:SetWidth(260)
  r.state = K.Text(r, 11, C.dim)
  r.state:SetPoint("LEFT", r, "LEFT", 292, 0)
  r.state:SetWidth(110)
  r.mem = K.Text(r, 12, nil, "RIGHT")
  r.mem:SetPoint("LEFT", r, "LEFT", 408, 0)
  r.mem:SetWidth(80)
  r.cpu = K.Text(r, 12, nil, "RIGHT")
  r.cpu:SetPoint("LEFT", r, "LEFT", 494, 0)
  r.cpu:SetWidth(100)
  r.box:SetScript("OnClick", function()
    local e = r.e
    if not e then return end
    if ns.SetEnabled(e.name, not e.enabled) then
      e.enabled = not e.enabled
      ns.Refresh(false)
    end
  end)
  r:SetScript("OnEnter", AddonTip)
  r:SetScript("OnLeave", function() GameTooltip:Hide() end)
  return r
end

local function UpdateAddonRow(r, e)
  r.e = e
  r.mark:SetShown(e.enabled)
  local c = e.loaded and C.text or C.dim
  r.title:SetTextColor(c[1], c[2], c[3], 1)
  r.title:SetText(e.lib and (e.plain .. "  |cff777777library|r") or e.title)
  local s, hex = ns.State(e)
  r.state:SetText(K.Colored(s, hex))
  r.mem:SetText(ns.FmtMem(e.mem))
  r.cpu:SetText(ns.FmtCpu(e.cpu))
end

local function MakeOverlapRow(parent)
  local r = K.Row(parent)
  r.text = K.Text(r, 12)
  r.text:SetPoint("LEFT", r, "LEFT", 6, 0)
  r.text:SetWidth(380)
  r.mem = K.Text(r, 12, nil, "RIGHT")
  r.mem:SetPoint("LEFT", r, "LEFT", 390, 0)
  r.mem:SetWidth(80)
  r.cpu = K.Text(r, 12, nil, "RIGHT")
  r.cpu:SetPoint("LEFT", r, "LEFT", 474, 0)
  r.cpu:SetWidth(60)
  r.btn = K.Button(r, "Turn off", 70, 18)
  r.btn:SetPoint("RIGHT", r, "RIGHT", -2, 0)
  r:SetScript("OnEnter", AddonTip)
  r:SetScript("OnLeave", function() GameTooltip:Hide() end)
  return r
end

local function UpdateOverlapRow(r, item)
  r.e = item.e
  if item.group then
    r.text:SetText(K.Colored(item.group, "ffe6c77a") .. "  |cff999999" .. item.count .. " loaded addons do this|r")
    r.mem:SetText("")
    r.cpu:SetText("")
    r.btn:Hide()
  else
    local e = item.e
    r.text:SetText("     " .. e.title .. ((not e.enabled) and "  |cfff2a659off after reload|r" or ""))
    r.mem:SetText(ns.FmtMem(e.mem))
    r.cpu:SetText(ns.FmtCpu(e.cpu))
    r.btn:SetShown(e.enabled and e.name ~= ADDON)
    r.btn:SetScript("OnClick", function()
      if ns.SetEnabled(e.name, false) then
        e.enabled = false
        ns.Refresh(false)
      end
    end)
  end
end

local function MakeProfileRow(parent)
  local r = K.Row(parent)
  r.name = K.Text(r, 12)
  r.name:SetPoint("LEFT", r, "LEFT", 6, 0)
  r.name:SetWidth(240)
  r.info = K.Text(r, 11, C.dim)
  r.info:SetPoint("LEFT", r, "LEFT", 252, 0)
  r.info:SetWidth(200)
  r.del = K.Button(r, "Delete", 60, 18)
  r.del:SetPoint("RIGHT", r, "RIGHT", -2, 0)
  r.load = K.Button(r, "Load", 60, 18)
  r.load:SetPoint("RIGHT", r.del, "LEFT", -6, 0)
  return r
end

local function UpdateProfileRow(r, name)
  local p = ns.db.profiles[name] or {}
  r.name:SetText(name)
  r.info:SetText(format("%d addons on, saved %s", p.count or 0, p.saved and date("%Y-%m-%d", p.saved) or "?"))
  r.load:SetScript("OnClick", function() ns.LoadProfile(name) end)
  r.del:SetScript("OnClick", function()
    K.Confirm("Delete the profile " .. name .. "?", function()
      ns.DeleteProfile(name)
      ns.Refresh(false)
    end)
  end)
end

local function ShowPage(p)
  for i, set in ipairs(pages) do
    for _, w in ipairs(set) do w:SetShown(i == p) end
  end
end

function ns.Refresh(withUsage)
  if not win or not win:IsShown() then return end
  local all = ns.Collect(withUsage ~= false)
  local loaded, mem = 0, 0
  for _, e in ipairs(all) do
    if e.loaded then
      loaded = loaded + 1
      mem = mem + (e.mem or 0)
    end
  end
  local mode = ns.mode == "profiler" and "recent average per frame" or (ns.mode == "legacy" and "total since reload" or "off")
  local text = format("%d addons, %d loaded.  Memory %s.  CPU: %s", #all, loaded, ns.FmtMem(mem), mode)
  if ns.pending then text = text .. "   |cfff2a659Reload to apply your changes|r" end
  summary:SetText(text)
  cpuBtn:SetShown(page == 1 and ns.CanLegacyProfile())
  ShowPage(page)
  if page == 1 then
    local q = strtrim(search:GetText() or ""):lower()
    local rows = {}
    for _, e in ipairs(all) do
      if (q == "" or e.lower:find(q, 1, true)) and not (ns.db.opt.hideLibs and e.lib) then rows[#rows + 1] = e end
    end
    list.SetData(ns.Sort(rows, ns.db.opt.sort))
  elseif page == 2 then
    local rows = {}
    for _, g in ipairs(ns.Overlaps(all)) do
      rows[#rows + 1] = { group = g.name, count = #g.addons }
      for _, e in ipairs(g.addons) do rows[#rows + 1] = { e = e } end
    end
    ovList.SetData(rows)
    pages.empty:SetShown(#rows == 0)
  else
    profList.SetData(ns.ProfileNames())
  end
end

local function Build()
  local o = ns.db.opt
  win = K.Window("AureliaProfilerWindow", "Aurelia  |cff999999Addon Profiler|r", 660, 470, ns.db.ui.pos)
  summary = K.Text(win, 11, C.dim)
  summary:SetPoint("TOPLEFT", win, "TOPLEFT", 16, -74)
  summary:SetPoint("RIGHT", win, "RIGHT", -16, 0)

  search = K.Input(win, 200, "Filter addons", function() ns.Refresh(false) end)
  search:SetPoint("TOPRIGHT", win, "TOPRIGHT", -16, -44)
  hdr = Header(win, { { "Addon", 26, 260 }, { "State", 292, 110 }, { "Memory", 408, 80, "RIGHT" }, { "CPU", 494, 100, "RIGHT" } }, -92)
  list = K.List(win, 22, MakeAddonRow, UpdateAddonRow)
  list:SetPoint("TOPLEFT", win, "TOPLEFT", 12, -110)
  list:SetPoint("BOTTOMRIGHT", win, "BOTTOMRIGHT", -12, 44)
  local sort = K.Select(win, 110, function()
    return { { value = "mem", text = "Sort: memory" }, { value = "cpu", text = "Sort: CPU" }, { value = "name", text = "Sort: name" } }
  end, function() return o.sort end, function(v)
    o.sort = v
    ns.Refresh(false)
  end)
  sort:SetPoint("BOTTOMLEFT", win, "BOTTOMLEFT", 16, 12)
  local refresh = K.Button(win, "Refresh", 70, 22, function() ns.Refresh(true) end)
  refresh:SetPoint("LEFT", sort, "RIGHT", 8, 0)
  local auto = K.Check(win, "Auto", function() return o.auto end, function(v)
    o.auto = v
    ns.StartTicker()
  end, "Refreshes memory and CPU every 3 seconds while this window is open.")
  auto:SetPoint("LEFT", refresh, "RIGHT", 12, 0)
  local libs = K.Check(win, "Hide libs", function() return o.hideLibs end, function(v)
    o.hideLibs = v
    ns.Refresh(false)
  end, "Hides libraries (Ace3, Lib...) from the list.")
  libs:SetPoint("LEFT", auto.label, "RIGHT", 14, 0)
  local chars = K.Check(win, "All chars", function() return o.allChars end, function(v) o.allChars = v end,
    "When on, turning an addon on or off applies to all your characters. When off, only to this one.")
  chars:SetPoint("LEFT", libs.label, "RIGHT", 14, 0)
  cpuBtn = K.Button(win, "CPU on/off", 84, 22, function() ns.ToggleLegacyProfile() end)
  cpuBtn:SetPoint("LEFT", chars.label, "RIGHT", 14, 0)
  K.Tip(cpuBtn, "CPU profiling", "Classic clients only measure CPU with profiling on. It slows the game a little: turn it off when you are done.")
  local reload = K.Button(win, "Reload UI", 84, 22, function() ReloadUI() end)
  reload:SetPoint("BOTTOMRIGHT", win, "BOTTOMRIGHT", -16, 12)

  ovList = K.List(win, 22, MakeOverlapRow, UpdateOverlapRow)
  ovList:SetPoint("TOPLEFT", win, "TOPLEFT", 12, -96)
  ovList:SetPoint("BOTTOMRIGHT", win, "BOTTOMRIGHT", -12, 44)
  local empty = K.Text(win, 12, C.dim, "CENTER")
  empty:SetPoint("CENTER", win, "CENTER", 0, 0)
  empty:SetText("No two loaded addons do the same job. Nice and tidy.")
  pages.empty = empty

  profName = K.Input(win, 220, "Profile name, e.g. Raid", nil)
  profName:SetPoint("TOPLEFT", win, "TOPLEFT", 16, -98)
  local save = K.Button(win, "Save which addons are on", 170, 22, function()
    if ns.SaveProfile(profName:GetText()) then
      profName:SetText("")
      profName:ClearFocus()
      ns.Refresh(false)
    end
  end)
  save:SetPoint("LEFT", profName, "RIGHT", 12, 0)
  profName:SetScript("OnEnterPressed", function() save:Click() end)
  profList = K.List(win, 24, MakeProfileRow, UpdateProfileRow)
  profList:SetPoint("TOPLEFT", win, "TOPLEFT", 12, -128)
  profList:SetPoint("BOTTOMRIGHT", win, "BOTTOMRIGHT", -12, 44)

  pages[1] = { search, hdr, list, sort, refresh, auto, libs, chars }
  pages[2] = { ovList }
  pages[3] = { profName, save, profList }
  tabs = K.Tabs(win, { "Addons", "Overlaps", "Profiles" }, function(i)
    page = i
    empty:Hide()
    ns.Refresh(false)
  end)
  win:SetScript("OnShow", function()
    ns.Refresh(true)
    ns.StartTicker()
  end)
  win:SetScript("OnHide", function()
    if ticker then
      ticker:Cancel()
      ticker = nil
    end
  end)
  list.Layout()
  ovList.Layout()
  profList.Layout()
  tabs.Select(1)
end

function ns.StartTicker()
  if ticker then
    ticker:Cancel()
    ticker = nil
  end
  if win and win:IsShown() and ns.db.opt.auto then
    ticker = C_Timer.NewTicker(3, function()
      if not InCombatLockdown() then ns.Refresh(true) end
    end)
  end
end

function ns.Show(p)
  if not ns.db then return end
  if not win then Build() end
  win:Show()
  tabs.Select(p or tabs.current or 1)
end

function ns.Toggle()
  if win and win:IsShown() then win:Hide() else ns.Show() end
end

function ns.CreateMinimap()
  ns.mm = K.MinimapButton("Interface\\Icons\\INV_Misc_Gear_01", ns.db.opt.minimap, function() ns.Toggle() end,
    "Aurelia: Addon Profiler", "Click to open. Drag to move.")
end

function ns.UpdateMinimap()
  if ns.mm then ns.mm:SetShown(not ns.db.opt.minimap.hide) end
end
