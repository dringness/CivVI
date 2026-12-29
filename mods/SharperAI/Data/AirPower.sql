-- Sharper AI: air power and air defense. Lobby switch: Air Power.

-- 1. Aircraft are worth 50% more to every computer civ.
-- This is the dose the game's own Airpower agenda uses.
INSERT INTO AiListTypes (ListType) VALUES ('CIV2P_AirPower');
INSERT INTO AiLists (ListType, LeaderType, System)
VALUES ('CIV2P_AirPower', 'TRAIT_LEADER_MAJOR_CIV', 'PseudoYields');
INSERT INTO AiFavoredItems (ListType, Item, Favored, Value)
VALUES ('CIV2P_AirPower', 'PSEUDOYIELD_UNIT_AIR_COMBAT', 1, 50);

-- 2. From the Modern Era, go for the aircraft technologies.
-- Tied to the era, so early research keeps its order.
INSERT INTO AiListTypes (ListType) VALUES ('CIV2P_AirTechs');
INSERT INTO AiLists (ListType, System) VALUES ('CIV2P_AirTechs', 'Technologies');
INSERT INTO AiFavoredItems (ListType, Item, Favored, Value) VALUES
('CIV2P_AirTechs', 'TECH_FLIGHT', 1, 0),
('CIV2P_AirTechs', 'TECH_ADVANCED_FLIGHT', 1, 0);
INSERT INTO Strategy_Priorities (StrategyType, ListType)
SELECT StrategyType, 'CIV2P_AirTechs' FROM Strategies
WHERE StrategyType = 'STRATEGY_MODERN_CHANGES';

-- 3. Build anti-air units. The game gives them no military value at all, so the AI has
-- little reason to train one. The boost is the one the game gives Settlers.
INSERT INTO AiListTypes (ListType) VALUES ('CIV2P_AntiAir');
INSERT INTO AiLists (ListType, LeaderType, System)
VALUES ('CIV2P_AntiAir', 'TRAIT_LEADER_MAJOR_CIV', 'Units');
INSERT INTO AiFavoredItems (ListType, Item, Favored, Value) VALUES
('CIV2P_AntiAir', 'UNIT_ANTIAIR_GUN', 1, 1),
('CIV2P_AntiAir', 'UNIT_MOBILE_SAM', 1, 1);

-- 4. Let up to two fighters join a city's defense and an attack on a walled city.
-- The game allows none in either.
UPDATE OpTeamRequirements SET MaxNumber = 2
WHERE TeamName IN ('City Defense', 'City Attack Force')
AND AiType = 'UNITTYPE_AIR' AND MaxNumber < 2;
