-- 9. War Caravans: connected cities gain Production, isolated cities lose it.
-- "Distant" means 10 or more tiles from your capital.
-- Any of your trade routes into a distant city pays the city that sent it Production for each kind
-- of strategic resource improved there. Later resources are worth more, so the value moves from
-- iron towns to oil towns. The payment is part of the route, so it ends when the route is plundered.
INSERT OR IGNORE INTO Requirements (RequirementId, RequirementType) VALUES
('CIVVI_WC_REQUIRES_DISTANT', 'REQUIREMENT_PLOT_NEAR_CAPITAL');
INSERT OR IGNORE INTO RequirementArguments (RequirementId, Name, Value) VALUES
('CIVVI_WC_REQUIRES_DISTANT', 'MinDistance', '10'),
('CIVVI_WC_REQUIRES_DISTANT', 'MaxDistance', '999');

CREATE TABLE CivviCaravanGoods (ResourceType TEXT PRIMARY KEY, Production INTEGER NOT NULL);
INSERT INTO CivviCaravanGoods (ResourceType, Production) VALUES
('RESOURCE_HORSES', 2), ('RESOURCE_IRON', 2), ('RESOURCE_NITER', 3), ('RESOURCE_COAL', 4),
('RESOURCE_OIL', 5), ('RESOURCE_ALUMINUM', 5), ('RESOURCE_URANIUM', 6);

INSERT INTO Requirements (RequirementId, RequirementType)
SELECT 'CIVVI_WC_REQUIRES_' || ResourceType, 'REQUIREMENT_CITY_HAS_RESOURCE_TYPE_IMPROVED' FROM CivviCaravanGoods;
INSERT INTO RequirementArguments (RequirementId, Name, Value)
SELECT 'CIVVI_WC_REQUIRES_' || ResourceType, 'ResourceType', ResourceType FROM CivviCaravanGoods;
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType)
SELECT 'CIVVI_WC_DISTANT_' || ResourceType, 'REQUIREMENTSET_TEST_ALL' FROM CivviCaravanGoods;
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId)
SELECT 'CIVVI_WC_DISTANT_' || ResourceType, 'CIVVI_WC_REQUIRES_DISTANT' FROM CivviCaravanGoods
UNION ALL
SELECT 'CIVVI_WC_DISTANT_' || ResourceType, 'CIVVI_WC_REQUIRES_' || ResourceType FROM CivviCaravanGoods;

-- The same effect gives Magnus his bonus for domestic routes ending in his city.
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
SELECT 'CIVVI_WC_GOODS_' || ResourceType, 'MODIFIER_PLAYER_CITIES_ADJUST_TRADE_ROUTE_YIELD_TO_OTHERS', 'CIVVI_WC_DISTANT_' || ResourceType
FROM CivviCaravanGoods;
INSERT INTO ModifierArguments (ModifierId, Name, Value)
SELECT 'CIVVI_WC_GOODS_' || ResourceType, 'YieldType', 'YIELD_PRODUCTION' FROM CivviCaravanGoods
UNION ALL
SELECT 'CIVVI_WC_GOODS_' || ResourceType, 'Amount', Production FROM CivviCaravanGoods
UNION ALL
SELECT 'CIVVI_WC_GOODS_' || ResourceType, 'Domestic', '1' FROM CivviCaravanGoods;
INSERT INTO TraitModifiers (TraitType, ModifierId)
SELECT 'TRAIT_LEADER_MAJOR_CIV', 'CIVVI_WC_GOODS_' || ResourceType FROM CivviCaravanGoods;
DROP TABLE CivviCaravanGoods;

-- The distant city gains too: 3 Production for each of your routes that arrives, 5 from the Industrial Era.
INSERT INTO Requirements (RequirementId, RequirementType, Inverse) VALUES
('CIVVI_WC_REQUIRES_HUMAN', 'REQUIREMENT_PLAYER_IS_HUMAN', 0),
('CIVVI_WC_REQUIRES_CLASSICAL', 'REQUIREMENT_GAME_ERA_ATLEAST_EXPANSION', 0),
('CIVVI_WC_REQUIRES_INDUSTRIAL', 'REQUIREMENT_GAME_ERA_ATLEAST_EXPANSION', 0),
('CIVVI_WC_REQUIRES_5_POP', 'REQUIREMENT_CITY_HAS_X_POPULATION', 0),
('CIVVI_WC_REQUIRES_NO_PALACE', 'REQUIREMENT_CITY_HAS_BUILDING', 1);
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
('CIVVI_WC_REQUIRES_CLASSICAL', 'EraType', 'ERA_CLASSICAL'),
('CIVVI_WC_REQUIRES_INDUSTRIAL', 'EraType', 'ERA_INDUSTRIAL'),
('CIVVI_WC_REQUIRES_5_POP', 'Amount', '5'),
('CIVVI_WC_REQUIRES_NO_PALACE', 'BuildingType', 'BUILDING_PALACE'),
('CIVVI_WC_REQUIRES_NO_PALACE', 'MustBeFunctioning', '0');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
('CIVVI_WC_DISTANT_CITY', 'REQUIREMENTSET_TEST_ALL'),
('CIVVI_WC_FROM_INDUSTRIAL', 'REQUIREMENTSET_TEST_ALL'),
('CIVVI_WC_HUMAN_FROM_CLASSICAL', 'REQUIREMENTSET_TEST_ALL'),
('CIVVI_WC_GROWN_CITY', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
('CIVVI_WC_DISTANT_CITY', 'CIVVI_WC_REQUIRES_DISTANT'),
('CIVVI_WC_FROM_INDUSTRIAL', 'CIVVI_WC_REQUIRES_INDUSTRIAL'),
('CIVVI_WC_HUMAN_FROM_CLASSICAL', 'CIVVI_WC_REQUIRES_HUMAN'),
('CIVVI_WC_HUMAN_FROM_CLASSICAL', 'CIVVI_WC_REQUIRES_CLASSICAL'),
('CIVVI_WC_GROWN_CITY', 'CIVVI_WC_REQUIRES_5_POP'),
('CIVVI_WC_GROWN_CITY', 'CIVVI_WC_REQUIRES_NO_PALACE');
INSERT INTO Modifiers (ModifierId, ModifierType, OwnerRequirementSetId, SubjectRequirementSetId) VALUES
('CIVVI_WC_ARRIVAL', 'MODIFIER_PLAYER_CITIES_ADJUST_TRADE_ROUTE_YIELD_FROM_OTHERS', NULL, 'CIVVI_WC_DISTANT_CITY'),
('CIVVI_WC_ARRIVAL_LATE', 'MODIFIER_PLAYER_CITIES_ADJUST_TRADE_ROUTE_YIELD_FROM_OTHERS', 'CIVVI_WC_FROM_INDUSTRIAL', 'CIVVI_WC_DISTANT_CITY'),
('CIVVI_WC_ISOLATED', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_MODIFIER', 'CIVVI_WC_HUMAN_FROM_CLASSICAL', 'CIVVI_WC_GROWN_CITY');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('CIVVI_WC_ARRIVAL', 'YieldType', 'YIELD_PRODUCTION'), ('CIVVI_WC_ARRIVAL', 'Amount', '3'),
('CIVVI_WC_ARRIVAL', 'Domestic', '1'),
('CIVVI_WC_ARRIVAL_LATE', 'YieldType', 'YIELD_PRODUCTION'), ('CIVVI_WC_ARRIVAL_LATE', 'Amount', '2'),
('CIVVI_WC_ARRIVAL_LATE', 'Domestic', '1'),
-- Isolation: every city except the capital loses 15% Production, from the Classical Era of the game and
-- from 5 population. Data cannot see routes, so connected cities show it too. The routes above pay back
-- more than it takes. Human players only.
('CIVVI_WC_ISOLATED', 'YieldType', 'YIELD_PRODUCTION'), ('CIVVI_WC_ISOLATED', 'Amount', '-15');
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES
('TRAIT_LEADER_MAJOR_CIV', 'CIVVI_WC_ARRIVAL'),
('TRAIT_LEADER_MAJOR_CIV', 'CIVVI_WC_ARRIVAL_LATE'),
('TRAIT_LEADER_MAJOR_CIV', 'CIVVI_WC_ISOLATED');

-- One extra trade route each at Foreign Trade, Medieval Faires and Colonialism.
INSERT INTO Modifiers (ModifierId, ModifierType) VALUES
('CIVVI_WC_CAPACITY_1', 'MODIFIER_PLAYER_ADJUST_TRADE_ROUTE_CAPACITY'),
('CIVVI_WC_CAPACITY_2', 'MODIFIER_PLAYER_ADJUST_TRADE_ROUTE_CAPACITY'),
('CIVVI_WC_CAPACITY_3', 'MODIFIER_PLAYER_ADJUST_TRADE_ROUTE_CAPACITY'),
('CIVVI_WC_PLUNDER', 'MODIFIER_PLAYER_UNITS_ADJUST_PLUNDER_YIELDS');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('CIVVI_WC_CAPACITY_1', 'Amount', '1'),
('CIVVI_WC_CAPACITY_2', 'Amount', '1'),
('CIVVI_WC_CAPACITY_3', 'Amount', '1'),
('CIVVI_WC_PLUNDER', 'Amount', '50');
INSERT INTO CivicModifiers (CivicType, ModifierId) VALUES
('CIVIC_FOREIGN_TRADE', 'CIVVI_WC_CAPACITY_1'),
('CIVIC_MEDIEVAL_FAIRES', 'CIVVI_WC_CAPACITY_2'),
('CIVIC_COLONIALISM', 'CIVVI_WC_CAPACITY_3');
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES
('TRAIT_LEADER_MAJOR_CIV', 'CIVVI_WC_PLUNDER');

-- Traders start at half cost and their cost rises half as much over the game. The minimum length of a
-- route drops by 10 turns before game speed is applied. Trader pace is fixed by the game: one tile a turn
-- on a route, whatever its Movement.
UPDATE Units SET Cost = 20, CostProgressionParam1 = 200 WHERE UnitType = 'UNIT_TRADER';
UPDATE GlobalParameters SET Value = '10' WHERE Name = 'TRADE_ROUTE_TURN_DURATION_BASE';

-- Raiders plunder 100% more in total: 50% above and 50% here. This is the same ability as in
-- CommerceRaiding.sql, so having both options on does not add it twice.
INSERT OR IGNORE INTO Types (Type, Kind) VALUES ('ABILITY_CIVVI_RAIDER', 'KIND_ABILITY');
INSERT OR IGNORE INTO TypeTags (Type, Tag) VALUES
('ABILITY_CIVVI_RAIDER', 'CLASS_NAVAL_RAIDER'), ('ABILITY_CIVVI_RAIDER', 'CLASS_LIGHT_CAVALRY');
INSERT OR IGNORE INTO UnitAbilities (UnitAbilityType, Name, Description) VALUES
('ABILITY_CIVVI_RAIDER', 'LOC_ABILITY_CIVVI_RAIDER_NAME', 'LOC_ABILITY_CIVVI_RAIDER_DESCRIPTION');
INSERT OR IGNORE INTO Modifiers (ModifierId, ModifierType) VALUES
('CIVVI_RAIDER_PLUNDER', 'MODIFIER_PLAYER_UNIT_ADJUST_PLUNDER_YIELDS');
INSERT OR IGNORE INTO ModifierArguments (ModifierId, Name, Value) VALUES
('CIVVI_RAIDER_PLUNDER', 'Amount', '50');
INSERT OR IGNORE INTO UnitAbilityModifiers (UnitAbilityType, ModifierId) VALUES
('ABILITY_CIVVI_RAIDER', 'CIVVI_RAIDER_PLUNDER');
