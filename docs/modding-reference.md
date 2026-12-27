# Modding reference

What you need to know to work on Civ VI mods for this project. We know of no complete official reference, so this page says where its facts come from.

"Checked locally" means read in December 2026 from the data a Steam copy left on a Mac, game version 1.0.12.54. That includes `Mods.sqlite`, where the game records the contents of every `.modinfo` file it finds, including those of its own DLC.

## Where files live

Each mod is a folder inside the game's `Mods` folder.

| Setup | `Mods` folder | Confidence |
| --- | --- | --- |
| macOS, Steam | `~/Library/Application Support/Sid Meier's Civilization VI/Sid Meier's Civilization VI/Mods` | Likely, see below |
| Windows, Steam | `Documents\My Games\Sid Meier's Civilization VI\Mods` | Widely reported, not checked by us |
| Windows, Epic | `Documents\My Games\Sid Meier's Civilization VI (Epic)\Mods` | Reported by players, not checked by us |

**The game's name appears twice in the macOS path.** Many guides use `Sid Meier's Civilization VI/Mods`, with the name once. Both folders existed on the Mac we checked. The outer one had not changed since 2022, but the game was still updating its Hall of Fame file next to the inner one in December 2026. Both `Mods` folders were empty, so we have not seen a mod load from either. Confirm it with a test mod.

On Windows, `Documents` may be redirected into OneDrive, so tools should ask Windows for its location instead of assuming it.

Workshop mods are stored separately, under `steamapps/workshop/content/289070/<workshop id>/`. 289070 is Civ VI's Steam app id.

### Logs and caches

On macOS with Steam these are in `~/Library/Application Support/Sid Meier's Civilization VI/Firaxis Games/Sid Meier's Civilization VI/` (checked locally):

| File | Use |
| --- | --- |
| `Logs/Modding.log` | Which mods were found, enabled and loaded |
| `Logs/Database.log` | XML and SQL errors |
| `Logs/UserInterface.log` | Interface messages |
| `Logs/net_connection_debug.log`, `Logs/net_message_debug.log` | Network activity, useful for a desync |
| `Cache/DebugGameplay.sqlite` | The gameplay database of the last game loaded, after its rules and mods were applied |
| `Cache/DebugConfiguration.sqlite` | The game setup database, with the lobby options |
| `Mods.sqlite` | Every mod the game knows about and what its `.modinfo` contains |

Mod guides also mention `Logs/Lua.log` for Lua errors and `print` output. The Mac we checked had no such file.

Open the databases read-only, or work on a copy.

## How a mod is put together

A mod needs one `.modinfo` file, which is XML, plus the files it lists. This one changes a gameplay value only when Gathering Storm rules are in use. It shows the format and **has not been loaded in the game**.

```xml
<?xml version="1.0" encoding="utf-8"?>
<Mod id="REPLACE-WITH-A-NEW-GUID" version="1">
  <Properties>
    <Name>Two Player Example</Name>
    <Teaser>Example only</Teaser>
    <Description>Makes Scouts cheaper.</Description>
    <Authors>CivVI contributors</Authors>
    <CompatibleVersions>2.0</CompatibleVersions>
  </Properties>
  <Dependencies>
    <Mod id="4873eb62-8ccc-4574-b784-dda455e74e68" title="Expansion: Gathering Storm" />
  </Dependencies>
  <ActionCriteria>
    <Criteria id="GatheringStorm">
      <RuleSetInUse>RULESET_EXPANSION_2</RuleSetInUse>
    </Criteria>
  </ActionCriteria>
  <InGameActions>
    <UpdateDatabase id="ExampleGameplay" criteria="GatheringStorm">
      <Properties>
        <LoadOrder>100</LoadOrder>
      </Properties>
      <File>Data/Example.sql</File>
    </UpdateDatabase>
  </InGameActions>
  <Files>
    <File>Data/Example.sql</File>
  </Files>
</Mod>
```

`Data/Example.sql`:

```sql
UPDATE Units SET Cost = 25 WHERE UnitType = 'UNIT_SCOUT';
```

### The parts

- **`id`** is a unique GUID. Modders on CivFanatics report that when two mods share an id, one is ignored.
- **`version`** is a whole number. Modders report that `1.5` is read as `1`.
- **`FrontEndActions`** run for the main menu and game setup. **`InGameActions`** run when a game starts or loads. Gameplay changes go in `InGameActions`.
- **`LoadOrder`** is a signed whole number, and lower numbers load earlier. Set it explicitly when you change something that the game or another mod also changes.
- **`Files`** should list every file in the mod.
- **`AffectsSavedGames`** set to `0` is used by some mods that don't change gameplay. Players report that it lets them be switched on or off for an existing save. Don't set it to `0` on a mod that changes gameplay.
- **Lobby defaults** in the `Parameters` table are compared by type. Write numbers unquoted in SQL: `DefaultValue = 3` works, and `'3'` makes the lobby pick its first choice. This comes from reading the setup script that ships with Multiplayer Helper.

### Values used by the game's own content

Checked locally:

| Purpose | Value |
| --- | --- |
| Gathering Storm mod id | `4873eb62-8ccc-4574-b784-dda455e74e68` |
| Rise and Fall mod id | `1B28771A-C749-434B-9053-D1380C553DE9` |
| Gathering Storm rules | `RuleSetInUse` with `RULESET_EXPANSION_2` |
| Rise and Fall rules | `RuleSetInUse` with `RULESET_EXPANSION_1` |
| Base game rules | `RuleSetInUse` with `RULESET_STANDARD` |

Other criteria in use are `GameCoreInUse`, `ModInUse`, `ModIsEnabled`, `LeaderPlayable` and `ConfigurationValueMatches`.

These action types are also in use there. The descriptions are our summary:

| Action | Use |
| --- | --- |
| `UpdateDatabase` | Change data with XML or SQL |
| `UpdateText` | Add or change text |
| `UpdateIcons`, `UpdateColors`, `UpdateArt`, `UpdateAudio` | Change presentation |
| `AddGameplayScripts` | Run Lua that takes part in gameplay |
| `AddUserInterfaces` | Add a new interface screen |
| `ReplaceUIScript` | Replace the Lua behind an existing screen |
| `ImportFiles` | Make files available to override or include |

Two mods that replace the same screen can conflict. Check for this before you combine interface mods.

## Avoiding desyncs

A desync is when the two players' computers disagree about the state of the game. Mod authors and players name mismatched mod versions and local edits as causes.

- Both players need the same files, with the same contents, in every enabled mod.
- Don't mix a Workshop copy and a local copy of the same mod. The Workshop copy can update by itself on one computer.
- Prefer database changes to Lua when either would do.
- In gameplay Lua, don't use `math.random`, the clock, the local player's identity or interface state to decide anything. Use `Game.GetRandNum`. Don't use `TerrainBuilder.GetRandomNumber` during play: the desync in Better Balanced Game 7.5.1 is attributed to it, because it is not synchronized after a save is loaded or a player rejoins.
- Don't rely on the order in which `pairs()` returns entries when that order affects gameplay. Sort first.
- Interface Lua should not change game state directly. It should send a normal game request, as the built-in interface does.

Apart from the `TerrainBuilder` finding, which comes from reading that mod's code, the Lua rules are general practice for multiplayer games of this kind. We have not tested any of them in Civ VI.

## Playing across platforms

Both players use Steam on a Mac, so none of the limits below should apply. They matter if either player changes computer or store.

- Aspyr publishes the Mac version. According to search excerpts of its [Civ VI FAQ](https://support.aspyr.com/hc/en-us/articles/213487546-Civilization-VI-FAQ), Steam players can play together when their versions match, and Mac Steam cannot play with the Epic version. We have not read the full page, so check it before relying on this.
- [Apple's listing](https://apps.apple.com/app/1123795278) describes the Mac App Store version as having local multiplayer only, also according to a search excerpt.
- Mac and Windows crossplay has broken before, as [reported in 2020](https://kotaku.com/civilization-vi-s-crossplay-randomly-broke-last-week-b-1843886755). Compare the version numbers on both computers before you blame a mod.

## Further reading

- [CivFanatics: Civ6 ModInfo Schema](https://forums.civfanatics.com/threads/civ6-modinfo-schema.606784/), unofficial and dated 2016 to 2019
- [Civilization Wiki: Modding (Civ6)](https://civilization.fandom.com/wiki/Modding_(Civ6))
- [CivFanatics: Civ VI modded multiplayer desync](https://forums.civfanatics.com/threads/civ-vi-modded-multiplayer-desync.641154/)
