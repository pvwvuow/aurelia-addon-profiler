# Changelog

## 1.0.3

- The minimap button and the addon list now show the new Aurelia icon: the A with a big sun inside our own
  gold ring (1.0.2 still carried the old picture).

## 1.0.2

- The Aurelia minimap button has its own gold ring and no longer raises an error while you drag it.
- Tooltip handling of the shared kit is safe on clients that hide tooltip data from addons.

## 1.0.1

- One round Aurelia button on the minimap (the A with the sun) for all your Aurelia addons. Hover it to see
  every addon at a glance, click to open one, drag to move it. Showing, hiding and moving it is shared.
- `/aurelia test` checks every installed Aurelia addon in your own game and gives a report to copy.
- `/aurelia minimap` shows or hides the button. The addon list shows the Aurelia icon.

## 1.0.0

- First release: memory and CPU for every addon, sortable and filterable.
- Overlaps: finds loaded addons that do the same job (two bag addons, two damage meters, a UI pack plus a bag addon, ...).
- Turn addons on or off from the list (this character or all characters), then reload once.
- Profiles: save which addons are on ("Raid", "Leveling") and switch with one click or `/aprof load <name>`.
- CPU from the Blizzard profiler on Retail; on Classic clients CPU profiling can be switched on and off.
