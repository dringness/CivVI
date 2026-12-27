-- Sharper AI, version 1. Data only: AI preference tables, nothing a player's own turn uses.
-- Delete any numbered block to switch that change off.

-- 1. Production first.
-- Every computer civ values Production 60 points more, on top of the game's own 25.
-- The CIVVIS project measured this dose in 14 real games: about 27% more Science
-- (95% interval 5 to 54%) and 17% more cities at turn 100.
INSERT INTO AiListTypes (ListType) VALUES ('CIV2P_ProductionFirst');
INSERT INTO AiLists (ListType, LeaderType, System)
VALUES ('CIV2P_ProductionFirst', 'TRAIT_LEADER_MAJOR_CIV', 'Yields');
INSERT INTO AiFavoredItems (ListType, Item, Favored, Value)
VALUES ('CIV2P_ProductionFirst', 'YIELD_PRODUCTION', 1, 60);

-- 2. A second settling party, only while the game's own rapid expansion strategy is on.
-- The game normally runs one settling party at a time. Tying the extra one to that
-- strategy keeps it off when the AI is not in an expansion phase.
INSERT INTO AiListTypes (ListType) VALUES ('CIV2P_SecondSettlers');
INSERT INTO AiLists (ListType, System) VALUES ('CIV2P_SecondSettlers', 'AiOperationTypes');
INSERT INTO AiFavoredItems (ListType, Item, Favored, Value)
VALUES ('CIV2P_SecondSettlers', 'OP_SETTLE', 1, 1);
INSERT INTO Strategy_Priorities (StrategyType, ListType)
SELECT StrategyType, 'CIV2P_SecondSettlers' FROM Strategies
WHERE StrategyType = 'STRATEGY_RAPID_EXPANSION';

-- 3. Anti-air guns are not siege weapons.
-- An attack on a walled city needs one unit tagged UNITTYPE_SIEGE_ALL. The game gives
-- that tag to anti-air units, so an army can count itself ready with no way through walls.
DELETE FROM UnitAiInfos
WHERE AiType = 'UNITTYPE_SIEGE_ALL' AND UnitType IN ('UNIT_ANTIAIR_GUN', 'UNIT_MOBILE_SAM');

-- 4. Up to three bombers in an attack on a walled city. The game allows one.
UPDATE OpTeamRequirements SET MaxNumber = 3
WHERE TeamName = 'City Attack Force' AND AiType = 'UNITTYPE_AIR_SIEGE' AND MaxNumber < 3;
