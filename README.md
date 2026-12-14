# Roblox Dev Toolkit v0.5.2 (experimental)

Install RobloxDevToolkit.rbxmx in the Studio local Plugins folder, replacing the previous version. Restart Studio.

## Interface editor
Choose Shop, Inventory or Main menu. Edit title, accent, width and individual item names, prices and optional numeric image asset IDs. Add/remove up to 50 items. Preview inside the plugin; regenerate the interface after editing. Generated UI scrolls. X closes the preview in edit mode and generated UI in Play. Use Hide menus in editor to hide generated UI; Show menus before Play. Shop buttons are UI placeholders, not purchases. Inventory is not a data system.

## Test checklist
- Add 10 items, remove one, edit names and preview; scroll and close.
- Generate UI, start Play, click an item and X.
- Test forest, desert, snow, undo, inspection and snapshot in a blank place.

Static package checks only; Roblox Studio execution not verified. MIT: retain the existing repository LICENSE.

## 0.5.2
Preview width and refresh, preset confirmation, price validation, generated menu replacement, vegetation spacing and restore safeguards. Editor preview closes independently of game GUI. Generated GUI closes during Play. Runtime testing in Studio is still required.


## 0.5.2
Separate dockable preview; category navigation; responsive item grid; generated menus start hidden in edit mode and are enabled by their LocalScript in Play. Use Hide generated menus to hide older generated interfaces tagged by the toolkit. Runtime testing in Studio is still required. Purchase buttons are templates only.
