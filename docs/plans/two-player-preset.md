# Two Player Preset and small tweaks

Status: design only, 2026-12-27. Nothing here has been built into the package or run in the game.

## Ranked list

Build a lobby preset first. It fills in the right settings for two rivals, so neither player has to remember them before each game.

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

## Build first: Two Player Preset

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
| Score victory | 250 turns | 250 turns | Same as BBG Default |
| Barbarian Tribes (BBG) | Balanced | Standard | Avoids code linked to a desync |
| Map size | Small | Small | Built for 6 civs, so 5 have room. Tiny is built for 4 |
| Players on Small | 6 | 5 | Two humans plus three |
| City-states on Small | 9 | 9 | Left alone; five civs compete for them |
| Game speed | Online | Online | Already the multiplayer default |
| Turn mode | Simultaneous | Dynamic | Meant to alternate turns between warring players |

**Barbarians.** BBG's default places camps with a random number generator that can differ between players after a save is loaded, according to a [proposed fix](https://github.com/CivilizationVIBetterBalancedGame/BetterBalancedGame/pull/690). The code is in 7.5.1; the desync itself has not been reproduced here. The cost of Standard is losing BBG's balanced camp placement.

**Dynamic turns.** Simultaneous turns reward the fastest click in a war. If Dynamic turns drag, use the game's own turn timer or switch back in the lobby.

**Already done elsewhere?** Multiplayer Helper has duel presets, but it is not in the chosen set and they restrict trades and alliances.

### File 1: preset.sql

```sql
-- Lobby defaults for two rivals plus three computer civs. Runs after Better Balanced Game's own lobby file.
UPDATE Parameters SET DefaultValue = '3' WHERE ParameterId = 'VictoryMasterSlider';      -- Requirements: Custom
UPDATE Parameters SET DefaultValue = '0' WHERE ParameterId = 'VictoryReligiousSetting';  -- Standard
UPDATE Parameters SET DefaultValue = '3' WHERE ParameterId = 'VictoryDiploSetting';      -- Off
UPDATE Parameters SET DefaultValue = '3' WHERE ParameterId = 'VictoryDominationSetting'; -- Territorial: Off, as in BBG Default
UPDATE Parameters SET DefaultValue = '0' WHERE ParameterId = 'VictoryConquestSetting';   -- On: every original capital
UPDATE Parameters SET DefaultValue = '2' WHERE ParameterId = 'VictoryCulturalSetting';   -- Earliest, as in BBG Default
UPDATE Parameters SET DefaultValue = '0' WHERE ParameterId = 'VictoryScienceSetting';    -- Standard
UPDATE Parameters SET DefaultValue = '0' WHERE ParameterId = 'VictoryScoreSetting';      -- 250 turns
UPDATE Parameters SET DefaultValue = '0' WHERE ParameterId = 'BarbariansSetting';        -- Standard
UPDATE Parameters SET DefaultValue = 'MAPSIZE_SMALL' WHERE ParameterId = 'MapSize';
UPDATE Parameters SET DefaultValue = 'GAMESPEED_ONLINE' WHERE ConfigurationId = 'GAME_SPEED_TYPE';
UPDATE Parameters SET DefaultValue = 'TURNPHASE_DYNAMIC' WHERE ParameterId = 'TurnPhaseType';
UPDATE MapSizes SET DefaultPlayers = 5 WHERE MapSizeType = 'MAPSIZE_SMALL' AND Domain IN ('StandardMapSizes', 'ExtraStandardMapSizes');
```

This was run in a test database holding the real lobby rows from BBG 7.5.1 and BBM. Every BBG value it sets is one BBG allows, and the map size and player count rows match. It also ran cleanly against a copy of the base game's own lobby database, version 1.0.12.54, where the map size, speed, turn mode and player count lines all took effect. Whether the lobby shows the new values still needs the real game.

### File 2: TwoPlayerPreset.modinfo

```xml
<?xml version="1.0" encoding="utf-8"?>
<Mod id="90893b94-48d8-4ff7-a89c-cf47fd219198" version="1">
  <Properties>
    <Name>Two Player Preset</Name>
    <Description>Fills in the lobby settings for a two player rivalry on Better Balanced Game.</Description>
    <Teaser>Lobby defaults for two rivals.</Teaser>
    <Authors>CivVI two player package</Authors>
    <CompatibleVersions>2.0</CompatibleVersions>
  </Properties>
  <Dependencies>
    <Mod id="4873eb62-8ccc-4574-b784-dda455e74e68" title="Expansion: Gathering Storm"/>
    <Mod id="cb84075d-5007-4207-b662-c35a5f7be260" title="Better Balanced Game"/>
  </Dependencies>
  <FrontEndActions>
    <UpdateDatabase id="TWOP_Preset">
      <Properties><LoadOrder>300000000</LoadOrder></Properties>
      <File>preset.sql</File>
    </UpdateDatabase>
  </FrontEndActions>
  <Files>
    <File>preset.sql</File>
  </Files>
</Mod>
```

### Tests

1. **Loads.** Enable the four chosen mods and this one, then restart the game. `Database.log` shows no new errors.
2. **Fills the lobby.** Create an online game and press Restore Defaults. Every row matches the Preset column above.
3. **Turn limit holds.** BBG's Custom option also switches the turn limit to a custom value. Confirm the lobby still shows 250 turns. If not, set the limit in the preset too.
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
