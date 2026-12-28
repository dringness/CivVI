# Future ideas

**Everything on this page is ideation and not due for implementation.** Nothing here is built, decided or scheduled. Don't start on any of it without the owner's go.

The four units are meant for two people trying to outthink each other. A smaller note is at the end.

## The Ambusher

Light infantry that the enemy can't see until they are right next to it.

- **Job:** hide in woods or a mountain pass, let the army march by, then kill the Supply Column behind it.
- **Strengths:** invisible from a distance, and never needs supply.
- **Weaknesses:** loses a straight fight, can't take cities, and is slow, so it has to be in place early.
- **Counter:** walk a Scout ahead of your army and guard your columns.

**Why it fits:** Horsemen are the fast raid you see coming. This is the slow trap you don't. If any forest might hide something, scouting and escorts matter all game.

**What could go wrong:** if columns already die too easily, this makes it worse.

**Unchecked: whether the hiding works on a new unit.** The game's data gives Scouts a late promotion, Camouflage, that hides them through the effect `MODIFIER_PLAYER_UNIT_ADJUST_HIDDEN_VISIBILITY`. The same effect on an ability of a new unit might work without a script. Nobody has tried it here. If it is ever picked up, test that first, along with how close an enemy must be to see it, whether the rival's screen really hides it online, and whether computer players can deal with it.

## The Tribute Collector: make turtling expensive

An unarmed unit that you park inside your rival's borders. Every turn it stays there it earns you gold, and more the closer it is to their capital.

- **Job:** win without storming a city. Bring an army, hold ground in their land and get paid until they come out and fight.
- **Counter:** kill it or capture it. It needs a real escort, and that escort needs supply.

**Why it fits:** it punishes sitting behind walls, more directly than anything we have.

**What could go wrong:** it could help whoever is already winning, so its income needs a cap.

**Unchecked:** nobody has looked at the game's data for this. It is the least likely of the four to work without a script.

## The War Convoy: production you can move, and steal

A safe, rich city builds it. You walk it to a frontier city and spend it there to rush a large part of a district. If your rival captures it on the road, they get to spend it.

- **The choice:** one fat convoy or three small ones? The short road or the safe one? How many guards can you spare?
- **Counter:** raid the road.

**Why it fits:** it turns supply lines at home into targets, as caravans already do.

**Unchecked:** nobody has looked at the game's data for this.

## The Decoy Column: bluffing

It looks exactly like a Supply Column to your rival, costs very little and supplies nobody.

- **Job:** fake an invasion in the north while the real one comes from the south, or bait their Horsemen into your Spearmen.
- **Counter:** scouting. A column with no army around it is suspicious.

**Why it fits:** hunting columns is a main plan in this mod, so a false one makes the hunter think twice. It looks like the simplest of the four to make.

**Unchecked:** nobody has looked at the game's data for this, including whether the rival can tell the two apart by name, icon or ability text.

## Smaller note: spies in a capital

A Listening Post always succeeds, even in a capital, while every other mission there is hard. Making it able to fail in a capital needs a script, so it stays as it is.
