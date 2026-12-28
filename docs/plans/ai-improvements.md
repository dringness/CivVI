# Improving the computer players

Status on 2026-12-28: Sharper AI 0.4 is written, in `drafts/SharperAI`, and passed checks against real game data. It has not been loaded in Civilization VI.

## The short answer

- **Smarter: modestly.** A mod can change what the AI values and how it assembles armies. Moving units and picking fights is compiled into the game, and its source was never released.
- **Stronger: a lot.** The game's own AI bonuses do that. They are set per player slot in the lobby and need no mod.
- **Drastically better play, safely, online: not available today.** The one project that replaces AI decisions with its own planner does so in single player only.

So the plan is to raise the AI's difficulty, add a small data-only mod that fixes weak priorities, makes diplomacy neutral and punishes weak defenses, and test bigger options one at a time.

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

## Step 2: Sharper AI 0.4, our first mod

Data only: no scripts and no resource bonuses. Six groups of changes, each with its own option in game setup.

| Option | What changes |
| --- | --- |
| Stronger Basics | Production valued 60 points more. A second settling party during rapid expansion. Anti-air guns no longer count as siege weapons. Up to three bombers per attack on a walled city |
| Air Power | Aircraft valued 50% more. Flight and Advanced Flight favored from the Modern Era. Anti-air units favored. Up to two fighters may defend a city or join an attack on a walled one, up from none |
| Active Scouting | One more land scout and one more naval scout. Scouts valued 50% more, spies 25% more |
| Fair Diplomacy | Identical neutral first impressions at every difficulty. Trade, delegations, embassies and open borders favored. Trade offers every 7 turns, was 10 |
| Opportunistic Attacks | Poorly defended cities become more attractive targets, well defended ones less. An attack on a walled city needs 7 units on hand, was 10 |
| Nuclear Weapons | Build Only by default. Standard and Retaliation are the other settings |

### Nuclear weapons: build, and only answer in kind

The goal is an AI that builds nukes and launches only after being nuked. **Data alone cannot promise exactly that.** The three settings:

| Setting | Builds nukes | Launches | Confidence |
| --- | --- | --- | --- |
| Build Only (default) | Favored | No planned launches, so no first strike and no retaliation | High. It sets the AI's limit on simultaneous nuclear attacks from two to zero |
| Retaliation (experimental) | Favored | Only during the game's Nuclear Emergency, which starts after somebody uses a nuke | Unknown. The game has the switch, but no attack plan in the data we checked uses it |
| Standard | Game's own habits | Game's own habits, so first strikes are possible | Known |

Even if Retaliation works, it is looser than "only if nuked first". Any nuke by anyone can trigger the emergency, and the AI may then target any enemy. It also needs the World Congress, so it fails if that is switched off.

An exact version needs a script that watches for nuclear strikes. That adds desync risk, so it is left out.

### Diplomacy: neutral by default

The stock game gives every pair of leaders a random first impression, and makes AIs more hostile at each difficulty level. [Players measured](https://forums.civfanatics.com/threads/first-impression-of-you.613161) 2 to -4 on Prince and -1 to -7 on Immortal. Sharper AI removes both parts, so both humans start at exactly zero with every AI. Luck no longer decides who the AI likes.

What you do still counts: settling on their border, broken promises and denouncements cost opinion as before. Friendship and alliances get no push, because [an AI that has declared friendship almost never attacks](https://github.com/MartinHalvorson/CIVVIS/blob/main/docs/CHEAT_SCALE.md).

### The buffer state: an ally to be won

An AI between two humans should be a prize that either can win. The game's own numbers allow it once the first impression is zero:

| Step | Opinion needed | How a player gets there |
| --- | --- | --- |
| Friendship | 5 | Delegation +3 and open borders +3, or an embassy +5 |
| Alliance | 15, plus Civil Service for both | Friendship +9, embassy +5 and open borders +3 make 17 |

Pleasing the AI's agenda, generous trades and keeping promises add more. The friendship bonus fades by 1 every 10 turns, so propose the alliance soon after Civil Service. Crowding its border, denouncements and wars cost opinion.

- **Protection has a term.** Friendships and alliances last 30 turns and must be renewed. While they last, the AI cannot declare war on you.
- **Sides matter.** Befriending the AI's enemy costs 6 opinion and allying with that enemy costs 8, so backing the wrong neighbor can lose it.
- **Neglect stays risky.** A neighbor you ignore stays neutral, and a neutral AI can still attack a weakly held city.

Reaching the number makes a yes possible, and the AI still decides. These values come from the Rise and Fall data, so confirm them in a Gathering Storm game.

### Opportunism: strike what is weak

The AI scores each city as a target, then subtracts the strength of units within 3 tiles. This formula was [worked out by the Real Strategy author](https://github.com/Infixo/Civ6-Real-Strategy/wiki/City-valuation). Sharper AI raises the base score and the troop penalty by 40% each:

| Total unit strength near the city | Change in target score |
| --- | --- |
| 0 | +148 |
| 60 | +79 |
| 130 | 0 |
| 250 | -138 |

The lesson for a human player is simple: garrison your border cities. Surprise wars and required odds stay at the game's own settings. The AI still wants a 50% chance against an unwalled city and 60% against a walled one, so quick attacks should not become reckless ones.

### What stays locked in the game

- A deliberate search for weak spots. The AI scouts unexplored land and does not patrol a known rival's border.
- The final decision to declare war, the price of a deal, how planes fly missions and which target a nuke hits.

### Risks to watch

- **Early losses.** A human who expands without troops is now a better target. That is intended, but it can decide a 1v1 if one human sits closer to the AI.
- **The contested middle.** Faster settling on Immortal may let an AI take the ground between the two humans.
- **Wasted production.** Under Build Only, AIs spend production and uranium on weapons they do not launch.

### Evidence

- Only the production change has a measured effect. CIVVIS dealt it to random AI seats in 14 real games: about 27% more science (95% interval 5 to 54%) and 17% more cities at turn 100. Those were Deity games against other AIs without Better Balanced Game, where every measured seat also followed CIVVIS research orders. Expect a smaller gain.
- Most other values copy the size the game uses for its own agendas, such as +50% for the Airpower agenda.

**Checked:** all 95 combinations of the options load without errors on a copy of a real Rise and Fall game database, and every unit, project, technology and action named exists there. After Better Balanced Game 7.5.1's SQL, the mod makes the same changes. The setup options load into the lobby database.

**Limits of that check:** 735 of Better Balanced Game's 4,410 statements failed, as expected for Gathering Storm content on a Rise and Fall database. The mod has not been loaded in the game or tested online.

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
5. **Diplomacy:** meet several Immortal AIs and open the relationship panel. No first impression should be listed for either human. Then court one AI and ignore another, and note the turn each friendship and alliance is accepted.
6. **Opportunism:** leave one border city empty and garrison another. Note which one an AI attacks, and when.
7. **Nukes:** start in the Atomic Era with three AIs at war. On Build Only, count devices built and confirm none are launched. On Retaliation, confirm no first strike, then nuke an AI and see whether it answers.

Stop and remove the mod if the game desyncs with it and not without it.
