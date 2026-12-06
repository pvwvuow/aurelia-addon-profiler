-- Addon Profiler: list, states, overlaps, enabling and profiles.
local ns = W.ns
W.ok(type(AureliaProfilerDB) == "table", "saved variables exist")
local list = ns.Collect(true)
W.eq(#list, #W.addons, "every addon is listed")
local by = {}
for _, e in ipairs(list) do by[e.name] = e end
W.eq(by.Bagnon.mem, 2400, "memory of a loaded addon")
W.eq(by.Recount.mem, nil, "no memory for an addon that is not loaded")
W.eq(ns.State(by.Recount), "disabled", "disabled addon")
W.eq(ns.State(by.Bagnon), "loaded", "loaded addon")
W.eq(ns.State(by.Blizzard_Test), "loads on demand", "load on demand")
W.ok(by.Ace3.lib, "Ace3 is a library")
if W.retail then W.eq(by.Details.cpu, 1.4, "CPU from the Blizzard profiler") else W.eq(by.Details.cpu, nil, "no CPU without profiling") end

local ov = ns.Overlaps(list)
W.eq(#ov, 1, "one overlap group")
W.eq(ov[1].name, "Bags", "Bagnon and AdiBags overlap")

ns.Sort(list, "mem")
W.eq(list[1].name, "Details", "sorted by memory")

W.ok(ns.SaveProfile("Everything"), "profile saved")
W.eq(AureliaProfilerDB.profiles.Everything.count, 5, "five addons were on")
W.ok(ns.SetEnabled("AdiBags", false), "turn AdiBags off")
W.eq(W.addons[2].enabled, false, "AdiBags is off")
W.ok(ns.pending, "a reload is pending")
W.eq(ns.State(ns.Collect(false)[2]), "off after reload", "state shows the pending change")
W.ok(not ns.SetEnabled("AureliaProfiler", false), "it cannot turn itself off")
W.eq(ns.ApplyProfile("Everything"), 1, "loading the profile turns AdiBags back on")
W.eq(W.addons[2].enabled, true, "AdiBags is on again")
W.eq(ns.ApplyProfile("Nope"), nil, "unknown profile")

W.slash("/aprof")
W.ok(W.findText("Bagnon"), "the window lists Bagnon")
W.slash("/aprof save Raid")
W.ok(AureliaProfilerDB.profiles.Raid, "slash save")
W.slash("/aprof load Raid")
