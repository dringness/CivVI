-- Sharper AI: neutral diplomacy. Lobby switch: Fair Diplomacy.
-- Treats every other civ alike, so neither human is favored.

-- 1. Neutral first impressions at every difficulty.
-- The game lowers a computer civ's first impression by 1 point per difficulty level.
-- This removes the penalty. The random part of the first impression stays.
UPDATE ModifierArguments SET Extra = '0'
WHERE ModifierId = 'STANDARD_DIPLOMACY_RANDOM' AND Name = 'DifficultyOffset';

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
