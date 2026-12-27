# Testing

`tests/run.sh` tests the installer, and `tests/check_mods.py` checks our own mods without the game. Neither shows that a mod works. For that, work through the three levels below in order, and say in the pull request which ones you completed.

If nothing has been tested in the game yet, start with the first game session.

## First game session

One person can do this, on a Mac with Civilization VI, Rise and Fall and Gathering Storm installed. It answers the most important open question, so write down what you see at each step.

1. Follow [Install or update](../README.md#install-or-update). Note the `Mods` folder and the match code that the installer prints.
2. Start the game and open **Additional Content**, then **Mods**. Look for the four mods in the README's table.
3. If the two Better Balanced mods are missing, the game reads another folder. Quit the game, and run the installer's uninstall line. Then install again with `--mods-dir` and the other folder from [Where files live](modding-reference.md#where-files-live), and look again:

   ```bash
   curl -fsSL https://raw.githubusercontent.com/dringness/CivVI/main/install.sh | bash -s -- --mods-dir "$HOME/Library/Application Support/Sid Meier's Civilization VI/Mods"
   ```

4. Enable the four mods and nothing else. Create a single-player game with Gathering Storm rules, and apply the [settings for every game](mods.md#settings-for-every-game).
5. Play 10 turns. Check that hovering over a policy card shows what it is worth.
6. Save, quit to the desktop, start the game again and load the save.
7. Look for errors in `Modding.log` and `Database.log`. See [Logs and caches](modding-reference.md#logs-and-caches).
8. Record the results in [status.md](status.md) and [modding-reference.md](modding-reference.md). If the installer picked the wrong folder, fix `find_mods_dir` in `install.sh`.

After that, try the drafts one at a time from level 2.

## 1. Check the files

An agent can do this without the game. Run `python3 tests/check_mods.py`, which covers the first two points and looks for clashing mod ids.

- Every `.modinfo` and `.xml` file is valid XML.
- Every file named in an action is also listed under `Files` and exists, with the same upper and lower case.
- The SQL runs on a copy of the game's databases and changes the rows you expect. This needs files from a computer that has run the game:

  ```bash
  python3 tests/check_mods.py --gameplay PATH/DebugGameplay.sqlite --config PATH/DebugConfiguration.sqlite
  ```

Both files are in the game's `Cache` folder. See [Logs and caches](modding-reference.md#logs-and-caches). The script opens them read-only and makes its changes in memory. The gameplay file reflects the last game that was loaded, so start a Gathering Storm game first, without the mod you are checking.

Never commit these files, because they are the publisher's data. The checks reported in the plans used files from one player's Mac, left by a Rise and Fall game. They are not in this repository, so repeat the checks with your own Gathering Storm files.

## 2. Load it alone

1. Copy the mod's folder from `drafts/` into the game's `Mods` folder, which the installer prints, and restart the game.
2. Enable it under Additional Content in the main menu.
3. Start a new game with Gathering Storm rules.
4. Check that the change is visible in the game.
5. Look for errors in `Modding.log` and `Database.log`.
6. Save, quit to the desktop, and load the save.
7. When you finish, remove the draft from the `Mods` folder, or turn it off before an online game.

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
