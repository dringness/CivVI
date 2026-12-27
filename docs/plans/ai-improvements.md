# Improving the computer players

Status: first mod built and checked against real game data, not yet run in the game. 27 December 2026.

## The short answer

- **Smarter: modestly.** A mod can change what the AI values and how it assembles armies. Moving units and picking fights is compiled into the game, and its source was never released.
- **Stronger: a lot.** The game's own AI bonuses do that. They are set per player slot in the lobby and need no mod.
- **Drastically better play, safely, online: not available today.** The one project that replaces AI decisions with its own planner does so in single player only.

So the plan is to raise the AI's difficulty, add a small data-only mod that fixes weak priorities, and test bigger options one at a time.

## What a mod can reach

| Area | Reach | Risk online |
| --- | --- | --- |
| What the AI values: production, settlers, districts, techs | Full, through data | Low |
| Army make-up, attack odds, number of operations | Full, through data | Low |
| Attack sequences (behavior trees) | Partial. Steps can be reordered, the steps themselves are fixed | Medium |
| Changing strategy during a game | Through scripts | Medium |
| Moving units, targeting, retreating | Compiled into the game | Not reachable with data |
| Yields, combat strength, starting units | Full | Low |

"Low" means the change is fixed data loaded identically on both computers before turn 1. Both players still need identical files.

## Step 1: Set the AI to Immortal in the lobby

Keep both humans on the same setting, Prince. Set each AI slot to Immortal. Go to Deity if they are still easy.

| AI level | Science, culture, faith | Production, gold | Combat strength | Extra start |
| --- | --- | --- | --- | --- |
| Prince | +8% | +20% | 0 | none |
| Emperor | +24% | +60% | +2 | 2 warriors, 1 builder, 1 settler |
| Immortal | +32% | +80% | +3 | 3 warriors, 2 builders, 1 settler |
| Deity | +40% | +100% | +4 | 4 warriors, 2 builders, 2 settlers |

Figures are [measured in real games by the CIVVIS project](https://github.com/MartinHalvorson/CIVVIS/blob/main/docs/CHEAT_SCALE.md). The step sizes match the game database we checked.

On turn 1, both humans should hover over their city yields and confirm no difficulty bonus appears. A 2017 report described humans receiving AI bonuses after difficulty was changed in a multiplayer lobby.

## Step 2: Sharper AI, our first mod

Four data changes. No scripts, bonuses or rule changes.

| Change | Why | Evidence |
| --- | --- | --- |
| Value production much more (+60 on top of 25) | The AI underbuilds | CIVVIS dealt this setting to random AI seats in 14 real games: about 27% more science (95% interval 5 to 54%) and 17% more cities at turn 100 |
| Run a second settling party during the game's own rapid expansion phase | The AI settles one city at a time | The limit is in the game data. Effect not measured |
| Stop counting anti-air guns as siege weapons | An army can set out for a walled city with nothing that breaks walls | The tag is in the game data. Effect not measured |
| Allow three bombers per attack on a walled city, up from one | Late attacks stall on walls | The limit is in the game data. Effect not measured |

**Checked:** the SQL runs without errors on a copy of a real Rise and Fall game database. It changes only the intended rows, all in tables that hold AI preferences. We also ran it after Better Balanced Game 7.5.1's SQL. Better Balanced Game changed no AI tables, so the two do not overlap.

**Limits of that check:** 735 of Better Balanced Game's 4,410 statements failed, as expected for Gathering Storm content on a Rise and Fall database. The mod has not been loaded in the game or tested online.

The production result came from Deity games against other AIs without Better Balanced Game, where every measured seat also followed CIVVIS research orders. Expect a smaller gain.

## Step 3: Compare against the existing options

Run only one AI mod at a time.

| Mod | Verdict | Reason |
| --- | --- | --- |
| [Real Strategy 2.3.1](https://forums.civfanatics.com/resources/real-strategy-ai.27195/) | Test as the alternative to Sharper AI | Gives the AI no bonuses. Its author supports multiplayer and it uses the game's shared random numbers. Player opinion is split. It passes data between interface and gameplay scripts, which adds desync risk. No license found, so each player would subscribe on Steam |
| [CIVVIS AI fix](https://github.com/MartinHalvorson/CIVVIS) | Watch, then test its network mode | MIT license. The full planner runs in single player only. Online it sets priorities and bonuses, and its authors call that experimental. Version 8 split 12 games evenly with the original AI |
| [RomanHoliday's AI Rework](https://steamcommunity.com/sharedfiles/filedetails/comments/3019772473) | Avoid | Players report crashes with Better Balanced Game and desyncs every round. The Steam page we read says the item was removed |
| AI+ | Avoid | Last updated March 2019 |

## Step 4: Only if the AI is still weak

1. **Bonuses that grow by era.** Swap some of the free settlers and warriors for bonuses that increase over time. This reduces early rushes and keeps the AI relevant late.
2. **Attack tuning.** Shorter target distances and different odds. Real Strategy does this, and some players call the result suicidally aggressive, so it needs game testing.
3. **Our own scripted planner.** A large project with high desync risk. Not recommended.

## What this means for the map and the new mechanics

- **Equal distance matters.** A stronger AI hurts whichever human sits closer. The map should place AIs evenly between the two humans.
- **Give AIs connected land.** On an island start the game cuts the AI's interest in land units by 90 points.
- **The AI ignores scripted features.** It will not plan around airlifts, radar or custom stacking. Those become human-only advantages, which suits human against human play but makes AIs easier targets.
- **New units need AI role tags** (`UnitAiInfos`), or the AI has no role for them. Passive effects work for the AI without any planning.

## Test plan

1. **Load:** new Gathering Storm game with only Sharper AI. Look for errors in `Database.log` and `Modding.log`.
2. **Stack:** add Better Balanced Game and Better Balanced Maps, with Barbarian Tribes on Standard. Play 50 turns, save, reload.
3. **Online:** two humans and three AIs for 50 turns. Save, reload, and have one player rejoin.
4. **Judge:** note each AI's cities, science and score at turns 50 and 100, with and without the mod. A few games can reveal breakage. Proving a strength gain takes around 20.

Stop and remove the mod if the game desyncs with it and not without it.
