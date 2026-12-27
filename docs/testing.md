# Testing

`tests/run.sh` tests the installer. Nothing tests the mods automatically yet, so work through these levels in order and say in the pull request which ones you completed.

## 1. Check the files

An agent can do this without the game running.

- Every `.modinfo` and `.xml` file is valid XML. With Python installed:

  ```bash
  python3 -c "import sys, xml.dom.minidom as m; [m.parse(f) for f in sys.argv[1:]]" path/to/Example.modinfo
  ```

- Every file named in an action is also listed under `Files` and exists, with the same upper and lower case.
- The SQL runs against a **copy** of `Cache/DebugGameplay.sqlite`, and changes the rows you expect. See [Logs and caches](modding-reference.md#logs-and-caches) for its location. The file reflects the last game that was loaded, so start a Gathering Storm game first. If your mod was enabled in that game, its changes are already in there. Some tables run the game's own `Make_Hash` function when you add rows, so register a stand-in first. In Python: `connection.create_function("Make_Hash", 1, lambda s: hash(s) & 0x7fffffff)`.

## 2. Load it alone

1. Put the mod in the game's `Mods` folder and restart the game.
2. Enable it under Additional Content in the main menu.
3. Start a new game with Gathering Storm rules.
4. Check that the change is visible in the game.
5. Look for errors in `Modding.log` and `Database.log`.
6. Save, quit to the desktop, and load the save.

## 3. Play it online with two people

Gameplay changes need this before we call them ready.

1. Compare the installer's match codes. The code covers all four mods. It doesn't cover which mods are switched on, the enabled DLC or the game version, so compare those too.
2. Apply the [settings for every game](mods.md#settings-for-every-game).
3. Start a new game with only the chosen mods and the mod you are testing enabled. Don't test on an old save.
4. Play at least 20 turns, and use the feature you changed. The turn count is a starting point, not a proven threshold.
5. Save, have both players leave, then load the save and continue.
6. Have one player disconnect and rejoin.

### If the game desyncs

1. Write down the turn, what each player had just done, and any message.
2. Copy the `Logs` folder on both computers before you restart the game, because a restart may overwrite it.
3. Compare match codes again.
4. Try again without mods. If it still desyncs, our mods are probably not the cause.
5. Otherwise, enable half of the mods at a time until you find the one responsible.

Don't commit logs to this public repository, because they can contain personal details such as your user name. Describe the relevant lines instead.
