# Testing

`tests/run.sh` tests the installer, and `tests/check_mods.py` checks our own mods without the game. Neither shows that a mod works. For that, work through the three levels below in order, and say in the pull request which ones you completed.

If nothing has been tested in the game yet, start with the first game session. To play the new rules with a friend, follow the [play test guide](play-test.md). It says which drafts and options to use in which order. This page has the technical steps behind it.

## First game session

One person can do this, on a Mac with Civilization VI, Rise and Fall and Gathering Storm installed. It answers the most important open question, so write down what you see at each step.

1. Follow [Install or update](../README.md#install-or-update). Note the `Mods` folder and the match code that the installer prints.
2. Start the game and open **Additional Content**, then **Mods**. Look for the three outside mods (Better Balanced Game, Better Balanced Maps, Better Report Screen) and our six: Rivals 1v1 Map, Warfare and Economy, Sharper AI, Two Player Preset, Policy Card Values and Border War.
3. If they are missing, the game reads another folder. Quit the game, and run the installer's uninstall line. Then install again with `--mods-dir` and the other folder from [Where files live](modding-reference.md#where-files-live), and look again:

   ```bash
   curl -fsSL https://raw.githubusercontent.com/dringness/CivVI/main/install.sh | bash -s -- --mods-dir "$HOME/Library/Application Support/Sid Meier's Civilization VI/Mods"
   ```

4. Enable the three mods by other authors, turn ours off, and use nothing else. Create a single-player game with Gathering Storm rules, and apply the [settings for every game](mods.md#settings-for-every-game).
5. Play 10 turns. Open the reports and check that the Policies tab shows what each policy is worth.
6. Save, quit to the desktop, start the game again and load the save.
7. Look for errors in `Modding.log` and `Database.log`. See [Logs and caches](modding-reference.md#logs-and-caches).
8. Record the results in [status.md](status.md) and [modding-reference.md](modding-reference.md). If the installer picked the wrong folder, fix `find_mods_dir` in `install.sh`.

After that, continue with the [play test guide](play-test.md#1-solo-check).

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

1. Run the [install line](../README.md#install-or-update), and restart the game. To test a change that isn't on `main` yet, run `./install.sh --source .` in your copy of the repository.
2. Enable it under Additional Content in the main menu.
3. Start a new game with Gathering Storm rules.
4. Check that the change is visible in the game.
5. Look for errors in `Modding.log` and `Database.log`.
6. Save, quit to the desktop, and load the save.
7. When you finish, turn the mod off if you don't want it in your next game.

## 3. Play it online with two people

Gameplay changes need this before we call them ready.

1. Compare the installer's match codes. The code covers every mod the installer put in place. It doesn't cover which mods are switched on, the enabled DLC or the game version, so compare those too.
2. Apply the [settings for every game](mods.md#settings-for-every-game).
3. Start a new game with only the chosen mods and what you are testing enabled. The [play test guide](play-test.md) puts several drafts into one game on purpose, so if one misbehaves, split them up here. Don't test on an old save.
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
