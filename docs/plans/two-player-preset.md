# Two Player Preset and small tweaks

Status on 2026-12-27: the Two Player Preset is written, in `drafts/TwoPlayerPreset`, and passes tests outside the game. It has not been loaded in Civilization VI. The other changes are ideas only.

## Ranked list

The lobby preset comes first. It fills in the right settings for two rivals, so neither player has to remember them before each game.

The list sits on top of the chosen mods: Better Balanced Game 7.5.1 (BBG), Better Balanced Maps (BBM), Extended Policy Cards and Better Report Screen. It assumes the two players are opponents with about three computer civs in the game, and that a lead should stay decisive, so nothing here helps the trailing player.

| Rank | Change | Problem it fixes | How it is made | Desync risk |
| --- | --- | --- | --- | --- |
| 1 | Two Player Preset | About a dozen settings to get right each game. One is linked to a desync, another lets wars go to whoever clicks first | Small database mod for the lobby | Low |
| 2 | Faster finish | A decided game drags on | BBG lobby settings, later part of the preset | None added |
| 3 | Remove the World Congress | Computer votes can swing results between the players | Database only | Low |

Desync ratings are a judgement. Database changes are safe as long as both players have identical files.

## What changes with two rivals and three computer civs

| Victory | [Rule](https://civilization.fandom.com/wiki/Victory_(Civ6)) | Two players only | With three computer civs |
| --- | --- | --- | --- |
| Religious | Majority religion in every civilization | Convert more than half of one player's cities | Convert four civs, so it is a real project |
| Domination | Hold every original capital | Take one city | Take four capitals; beating the human rival is not enough |
| Diplomatic | 20 points, whatever the player count | One other voter | Computer votes help decide it |
| Culture | Each tourist costs 200 Tourism × number of civilizations | Scales down | Scales up |
| Science | Finish the space projects | Unchanged | Unchanged |

- **Decided games.** Players say they [quit once they expect to lose](https://forums.civfanatics.com/threads/multiplayer-quitting-in-vi.575266). Having to take four capitals makes the dead time longer.
- **World Congress.** Regular sessions come every 20 turns at Online speed. [Votes decoded from logged games](https://github.com/MartinHalvorson/CIVVIS) show that a fully tied vote goes to the option chosen by the first player in turn order. With five voters that should come up less often than with two (inferred), so removing the Congress is optional.
- **War.** Simultaneous turns reward the fastest click, a [long-standing complaint](https://forums.civfanatics.com/threads/multiplayer-stable-click-race.691709/latest).
- **Waiting.** Computer players [move after the humans](https://forums.civfanatics.com/threads/simultaneous-dynamic-turn-mode.603116), so each one added lengthens every turn.

## Two Player Preset

The mod changes lobby defaults only. The host can still change any setting before starting.

| Setting | Default now | Preset | Why |
| --- | --- | --- | --- |
| Requirements (BBG) | BBG Default | Custom | Lets each victory be set separately |
| Religious victory | Standard | Standard | Fair with five civs. Turn it off for two-player-only games |
| Diplomatic victory | Earliest | Off | Computer votes would help pick the winner |
| Conquest victory | On | On | Needs all four other capitals |
| Territorial victory | Off | Off | Same as BBG Default |
| Culture victory | Earliest | Earliest | Same as BBG Default |
| Science victory | Standard | Standard | Same as BBG Default |
| Score victory | 250 turns | 250 turns | Same as BBG Default. The preset also sets the turn limit, because Custom would make it 500 |
| Barbarian Tribes (BBG) | Balanced | Standard | Avoids code linked to a desync |
| Map size | Small | Small | Built for 6 civs, so 5 have room. The [Rivals map](map-1v1.md) is designed for this size and player count |
| Players on Small | 6 | 5 | Two humans plus three |
| City-states on Small | 9 | 9 | Left alone; five civs compete for them. Rivals was tested with 9 |
| Game speed | Online | Online | Already the multiplayer default |
| Turn mode | Simultaneous | Dynamic | Meant to alternate turns between warring players |

**Barbarians.** BBG's default places camps with a random number generator that can differ between players after a save is loaded, according to a [proposed fix](https://github.com/CivilizationVIBetterBalancedGame/BetterBalancedGame/pull/690). The code is in 7.5.1; the desync itself has not been reproduced here. The cost of Standard is losing BBG's balanced camp placement.

**Dynamic turns.** Simultaneous turns reward the fastest click in a war. If Dynamic turns drag, use the game's own turn timer or switch back in the lobby.

**Map type.** The preset leaves it to the host. Once Rivals passes its own tests, making it the default is a one-line change.

**Already done elsewhere?** Multiplayer Helper has duel presets, but it is not in the chosen set and they restrict trades and alliances.

### The files

The mod is in [`drafts/TwoPlayerPreset`](../../drafts/TwoPlayerPreset): `preset.sql` holds the settings and `TwoPlayerPreset.modinfo` loads it after Better Balanced Game's own lobby file.

Two details are easy to break:

- **Leave numbers unquoted.** The lobby compares a default with its list of choices by type, so `'3'` does not match 3. An earlier draft of this plan quoted them. In the test below, Requirements then fell back to its first choice and Diplomatic victory stayed on.
- **Set the turn limit.** BBG's Custom option switches the turn limit to a custom value, and the game's default for that is 500 turns. The preset sets it to 250.

### Tests so far

The lobby's setup script was run outside the game on a copy of a real lobby database, version 1.0.12.54, with the lobby files of BBG 7.5.1, BBM 1.40.1 and Rivals 0.3 added. The script was the copy that ships with [Multiplayer Helper](https://github.com/CivilizationVIBetterBalancedGame/MultiplayerHelper), which may differ from the game's own. The database came from a Rise and Fall install, so the Gathering Storm rules entry was added by hand. The test script is not in this repository.

| Check | Result |
| --- | --- |
| New online lobby, with the Rivals map selected | Every row of the preset table holds, with 5 players, 9 city-states and a 250 turn limit |
| New solo lobby | The same, apart from Dynamic turns, which only exist online |
| Host changes Score victory to Early | The limit becomes 175 turns |
| Host changes Requirements back to BBG Default | BBG's own victory settings return |

This does not show that the game loads the mod, or what it does with the three spare slots.

### Tests

1. **Loads.** Enable the four chosen mods and this one, then restart the game. `Database.log` shows no new errors.
2. **Fills the lobby.** Create an online game and press Restore Defaults. Every row matches the Preset column above.
3. **Turn limit holds.** BBG's Custom option also switches the turn limit to a custom value. Confirm the lobby shows a limit of 250 turns.
4. **Reaches the game.** Set the three spare slots to computer players if the lobby leaves them open, then start. World Rankings shows Religious victory and no Diplomatic victory, with five civs in the game.
5. **Both sides agree.** The second player joins and sees the same settings.
6. **Dynamic turns work.** Declare war between the two humans and confirm turns alternate, then return to simultaneous at peace.
7. **Stays in sync.** Play 50 turns online between two Macs, save, reload and continue with no resync. Then swap hosts.

**Known limit.** The lobby may remember earlier settings in place of the defaults, which is why test 2 uses Restore Defaults.

## The other changes

### 2. Faster finish

- **Change:** set Science victory to Early, which makes late projects cheaper, and Score to 175 turns.
- **Existing mod:** BBG has both settings. They would become two changed lines in the preset.
- **Test:** play one full game and note the turn when both players knew who would win, and the turn it ended.
- **If that is not enough:** a scripted victory for taking the human rival's capital would end the game on the spot. That carries more desync risk, so it is only an idea for now.

### 3. Remove the World Congress

- **Change:** one database value, `WORLD_CONGRESS_INITIAL_ERA` set to 12, an era no game reaches. One modder [reports this worked](https://forums.civfanatics.com/threads/thoughts-on-world-congress-mods-and-balance.657483).
- **Existing mod:** BBG edits the resolutions and keeps the Congress.
- **Cost:** Diplomatic Favor loses its main use. Do this only if the Congress annoys the players after a full game.
- **Conflict:** the experimental Retaliation setting for nuclear weapons in [Sharper AI](ai-improvements.md#nuclear-weapons-build-and-only-answer-in-kind) needs the World Congress. Don't combine the two.
- **Test:** start in the Renaissance era and play 25 turns at Online speed with no session. Capture a city and confirm no special session opens.

## Considered and dropped

- **Catch-up bonuses** for the trailing player. Leads should stay decisive.

## Check on a real install

- Whether the lobby picks up Online speed, Dynamic turns and five players, and fills the spare slots with computer players.
- How Dynamic turns behave between two humans at war.
- The name and default of `WORLD_CONGRESS_INITIAL_ERA`. A cached game database did not contain it, but that cache may not come from a Gathering Storm game.

## Sources

- **Code read directly:** [Better Balanced Game 7.5.1](https://github.com/CivilizationVIBetterBalancedGame/BetterBalancedGame/tree/7.5.1), [Better Balanced Maps](https://github.com/CivilizationVIBetterBalancedGame/BetterBalancedStarts), [Multiplayer Helper](https://github.com/CivilizationVIBetterBalancedGame/MultiplayerHelper).
- **Rule details:** [CIVVIS](https://github.com/MartinHalvorson/CIVVIS), a fan-made rebuild of Civ VI checked against logged games.
- **Victory rules:** [Civilization Wiki](https://civilization.fandom.com/wiki/Victory_(Civ6)).
- **Player reports:** the forum threads linked above, each a handful of people.
