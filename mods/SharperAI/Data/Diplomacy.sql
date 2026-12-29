-- Sharper AI: neutral diplomacy. Lobby switch: Fair Diplomacy.
-- Treats every other civ alike, so neither human is favored.

-- 1. The same neutral first impression of everyone, at every difficulty.
-- The game gives each pair of leaders a random first impression and lowers a computer
-- civ's by 1 point per difficulty level. This removes both, so each human starts at zero
-- with every computer civ. Friendship is then won or lost by what a player does.
DELETE FROM TraitModifiers
WHERE TraitType = 'TRAIT_LEADER_MAJOR_CIV' AND ModifierId = 'STANDARD_DIPLOMACY_RANDOM';

-- 2. Favor ordinary dealings. Friendship, alliances and every kind of war are left
-- to the game, because a declared friend does not attack.
INSERT INTO AiListTypes (ListType) VALUES ('CIV2P_Diplomacy');
INSERT INTO AiLists (ListType, LeaderType, System)
VALUES ('CIV2P_Diplomacy', 'TRAIT_LEADER_MAJOR_CIV', 'DiplomaticActions');
INSERT INTO AiFavoredItems (ListType, Item, Favored, Value) VALUES
('CIV2P_Diplomacy', 'DIPLOACTION_PROPOSE_TRADE', 1, 0),
('CIV2P_Diplomacy', 'DIPLOACTION_DIPLOMATIC_DELEGATION', 1, 0),
('CIV2P_Diplomacy', 'DIPLOACTION_RESIDENT_EMBASSY', 1, 0),
('CIV2P_Diplomacy', 'DIPLOACTION_OPEN_BORDERS', 1, 0);

-- 3. Offer trades a little more often: every 7 turns instead of 10.
-- The game still prices each deal itself.
UPDATE GlobalParameters SET Value = '7' WHERE Name = 'AI_TURNS_BETWEEN_TRADES';
