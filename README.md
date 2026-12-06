# Addon Profiler & Manager: Aurelia

Which addon is eating your frames, and which two addons are doing the same job? One small window
answers both, and lets you switch whole addon sets with one click. Part of the Aurelia family.

## What it does

- **Addons**: memory and CPU of every addon, sorted by the heaviest, with a filter box.
- **Overlaps**: loaded addons that do the same job (bags, action bars, nameplates, meters, UI
  packs...). Turn one off right there.
- **Profiles**: save which addons are on as "Raid", "Leveling", "Gathering"... and switch later.
- **On/off**: tick or untick an addon, for this character or all characters, then Reload UI.

CPU: on Retail the game measures it by itself (average time per frame, recent). On Classic and
WoW Forever it needs CPU profiling, which the window can turn on and off (it slows the game a
little while on).

## Commands

- `/aprof` open the window (also the minimap button and the Retail addon compartment)
- `/aprof save <name>` save a profile, `/aprof load <name>` switch to it
- `/aprof cpu` CPU profiling on/off (Classic clients)
- `/aprof minimap` minimap button on/off

MIT licensed. Source: https://github.com/pvwvuow/aurelia-addon-profiler
