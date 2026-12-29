-- Sharper AI: scouting. Lobby switch: Active Scouting.

-- 1. One more land scout and one more naval scout. Values are percentages: 100 = one unit.
INSERT INTO AiListTypes (ListType) VALUES ('CIV2P_Scouts');
INSERT INTO AiLists (ListType, LeaderType, System)
VALUES ('CIV2P_Scouts', 'TRAIT_LEADER_MAJOR_CIV', 'AiScoutUses');
INSERT INTO AiFavoredItems (ListType, Item, Favored, Value) VALUES
('CIV2P_Scouts', 'DEFAULT_LAND_SCOUTS', 1, 100),
('CIV2P_Scouts', 'DEFAULT_NAVAL_SCOUTS', 1, 100);

-- 2. Scouts are worth 50% more, the dose of the game's own Explorer agenda.
-- Spies are worth 25% more: they are how the AI keeps watching a rival it has already met.
INSERT INTO AiListTypes (ListType) VALUES ('CIV2P_Intelligence');
INSERT INTO AiLists (ListType, LeaderType, System)
VALUES ('CIV2P_Intelligence', 'TRAIT_LEADER_MAJOR_CIV', 'PseudoYields');
INSERT INTO AiFavoredItems (ListType, Item, Favored, Value) VALUES
('CIV2P_Intelligence', 'PSEUDOYIELD_UNIT_EXPLORER', 1, 50),
('CIV2P_Intelligence', 'PSEUDOYIELD_UNIT_SPY', 1, 25);
