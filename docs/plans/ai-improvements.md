# Improving the computer players

Status: Sharper AI 0.2 built and checked against real game data, not yet run in the game. 27 December 2026.

## The short answer

- **Smarter: modestly.** A mod can change what the AI values and how it assembles armies. Moving units and picking fights is compiled into the game, and its source was never released.
- **Stronger: a lot.** The game's own AI bonuses do that. They are set per player slot in the lobby and need no mod.
- **Drastically better play, safely, online: not available today.** The one project that replaces AI decisions with its own planner does so in single player only.

So the plan is to raise the AI's difficulty, add a small data-only mod that fixes weak priorities and softens diplomacy, and test bigger options one at a time.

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

## Step 2: Sharper AI 0.2, our first mod

Data only: no scripts and no resource bonuses. Five groups of changes, each with its own on or off option in game setup.

| Option | What changes |
| --- | --- |
| Stronger Basics | Production valued 60 points more. A second settling party during rapid expansion. Anti-air guns no longer count as siege weapons. Up to three bombers per attack on a walled city |
| Air Power | Aircraft valued 50% more. Flight and Advanced Flight favored from the Modern Era. Anti-air units favored. Up to two fighters may defend a city or join an attack on a walled one, up from none |
| Nuclear Weapons | Nuclear weapons valued 60% more. Building projects, Nuclear Fission and the decision to launch all favored |
| Active Scouting | One more land scout and one more naval scout. Scouts valued 50% more, spies 25% more |
| Reasonable Diplomacy | Friendlier with difficulty, fewer surprise wars, more trade offers. Details below |

### What data can and cannot do for each request

| Request | Data can | Still up to the game |
| --- | --- | --- |
| Value nukes more | Push all three steps: want, build, launch | Targets and timing. It launches only at war, from bombers or nuclear submarines, and never from silos. It also needs uranium and a long enough game |
| Value aircraft and air defense | Raise value and research priority, and let fighters into attack and defense groups | How planes fly missions and where anti-air units stand |
| Scout and probe | More scouts, more spies | A deliberate search for weak spots. The AI scouts unexplored land. It does not patrol a known rival's border |
| More open to trade and alliances | Better opinion, and trade, friendship and alliances favored | The price it accepts in a deal |
| Less aggressive | Avoid surprise wars and require better odds before starting one | The final decision to declare war |

Each change is a nudge. How far behavior moves is unknown until games are played.

### Diplomacy by difficulty

Difficulty can drive this with data alone. **The stock game does the opposite of what we want:** each level above Warlord lowers an AI's first impression by 1 point. [Players measured](https://forums.civfanatics.com/threads/first-impression-of-you.613161) 2 to -4 on Prince and -1 to -7 on Immortal.

| Change | Prince | King | Emperor | Immortal | Deity |
| --- | --- | --- | --- | --- | --- |
| Average first impression, stock | -1 | -2 | -3 | -4 | -5 |
| Average first impression, Sharper AI (expected) | +1 | +2 | +3 | +4 | +5 |
| Lasting opinion bonus | 0 | 0 | +4 | +4 | +4 |
| Avoids surprise wars, favors trade and alliances | no | no | yes | yes | yes |

For scale, an embassy is worth +5 and a denouncement -9.

Two changes have no difficulty setting and apply at every level. An AI needs 60% odds to start an attack on an unwalled city (was 50%) and 70% on a walled one (was 60%). It may offer trades every 7 turns (was 10).

### Conflicts we designed around

- **Peaceful AIs that never use their weapons.** Only surprise wars are discouraged. Formal wars stay available, and attack rules during a war are unchanged. Fewer wars still means fewer nukes used.
- **An alliance that decides the 1v1.** Both humans get the same opinion bonus. Military alliances get no boost. An AI can still befriend one human, and that human's diplomacy earned it. If this swings games, agree on no AI alliances or switch this option off.
- **Lopsided trades.** The mod leaves deal pricing alone. Whether better opinion makes deals softer is a test item.
- **Leaders with strong characters.** Cyrus favors surprise wars and some leaders favor nukes or peace. Their own preferences may win.
- **Rapid expansion** lowers the AI's interest in land units by 25 points in the stock game. A more expansionist AI may be thinly defended.

### Evidence

- Only the production change has a measured effect. CIVVIS dealt it to random AI seats in 14 real games: about 27% more science (95% interval 5 to 54%) and 17% more cities at turn 100. Those were Deity games against other AIs without Better Balanced Game, where every measured seat also followed CIVVIS research orders. Expect a smaller gain.
- Most other values copy the size the game uses for its own agendas, such as +50% for the Airpower agenda.
- Players report that the stock AI [rarely](https://forums.civfanatics.com/threads/ai-use-of-nukes.638895) [uses nukes](https://forums.civfanatics.com/threads/dr-strangeciv-or-will-civ-6-learn-to-stop-worrying-and-love-the-bomb.661939).

**Checked:** all 31 combinations of the five options load without errors on a copy of a real Rise and Fall game database, and every unit, project, technology and action named exists there. After Better Balanced Game 7.5.1's SQL, the mod makes the same changes. The setup options load into the lobby database.

**Limits of that check:** 735 of Better Balanced Game's 4,410 statements failed, as expected for Gathering Storm content on a Rise and Fall database. The mod has not been loaded in the game or tested online. The game itself uses the per-difficulty column we rely on for just one AI list, so test that it works for diplomacy.

## Step 3: Compare against the existing options

Run only one AI mod at a time.

| Mod | Verdict | Reason |
| --- | --- | --- |
| [Real Strategy 2.3.1](https://forums.civfanatics.com/resources/real-strategy-ai.27195/) | Test as the alternative to Sharper AI | Gives the AI no bonuses. Its author supports multiplayer and it uses the game's shared random numbers. Player opinion is split. It passes data between interface and gameplay scripts, which adds desync risk. No license found, so each player would subscribe on Steam |
| [CIVVIS AI fix](https://github.com/MartinHalvorson/CIVVIS) | Watch, then test its network mode | MIT license. The full planner runs in single player only. Online it sets priorities and bonuses, and its authors call that experimental. Version 8 split 12 games evenly with the original AI |
| [RomanHoliday's AI Rework](https://steamcommunity.com/sharedfiles/filedetails/comments/3019772473) | Avoid | Players report crashes with Better Balanced Game and desyncs every round. |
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
5. **Diplomacy:** meet an Immortal AI and open the relationship panel. The line "They are open to a reasonable neighbor." should show +4. Repeat with a Prince AI, where it should be absent.
6. **Late game:** start in the Atomic Era with three AIs at war. Count aircraft, anti-air units, nuclear devices built and nuclear devices used.

Stop and remove the mod if the game desyncs with it and not without it.
