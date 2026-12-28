# Policy Card Values, draft mod

Untested draft. Nobody has loaded it in the game. Keep it out of `mods/` until it passes the checks below, because a fault here could break the government screen.

Hover over a policy card and the tooltip adds a line such as "Worth now: +12 Gold". It is our own replacement for Extended Policy Cards, written from scratch, so that nothing has to come from the Steam Workshop.

- **Needs Better Report Screen**, which does the calculation. Without a value, the card keeps its normal tooltip.
- **Interface only.** It changes nothing that the two computers share.
- **Assumption to check:** the game builds each card with a function called `RealizePolicyCard`. [Notes from another mod](https://github.com/flat-arther/Civ-VI-Accessibility-Integration/blob/main/docs/government.md) describe it, and we have not seen the game's own file. If the name is different, the mod does nothing and writes a line to the Lua log.

## Checked outside the game

- All files parse, and the file list matches the folder.
- With stand-ins for the game's functions, the tooltip gets its value. The card stays unchanged when Better Report Screen is missing, fails or finds no effect.

## Check in the game

1. Enable the three package mods and this one. Open the government screen and hover over cards, both in the list and in a slot. The value matches the Policies tab in the reports.
2. Drag a card into a slot, confirm the change, and reopen the screen.
3. Turn Better Report Screen off. The game should refuse to enable this mod, or the cards should work as usual.
4. Note how long the screen takes to open late in a game.
5. Leave the Dramatic Ages mode off. It replaces the same screen, and this draft does not support it.
