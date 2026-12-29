-- 9. War Caravans: the longer the road between two of your cities, the more its trade route pays.
-- Every route between your own cities gives the city that sends it 1 Production for every 2 tiles of road, and
-- 1 for every tile once the game reaches the Industrial Era. The direction does not matter: the capital can send to a
-- distant city, or the distant city to the capital, for the same pay. It comes every turn until the route ends or is
-- plundered. Computer players get it too.
-- The game's own effect for this pays by the tile (Hunza's gold, and Kublai Khan's science in Better Balanced Game).
-- Its modifier type only exists with the Gran Colombia and Maya pack, so both types get names of their own here.
INSERT INTO Types (Type, Kind) VALUES
('MODIFIER_CIVVI_ROUTE_YIELD_PER_TILE', 'KIND_MODIFIER'),
('MODIFIER_CIVVI_FOREIGN_ROUTE_YIELD_PERCENT', 'KIND_MODIFIER');
INSERT INTO DynamicModifiers (ModifierType, CollectionType, EffectType) VALUES
('MODIFIER_CIVVI_ROUTE_YIELD_PER_TILE', 'COLLECTION_OWNER', 'EFFECT_ADJUST_PLAYER_TRADE_ROUTE_YIELD_PER_PATH_TILE'),
('MODIFIER_CIVVI_FOREIGN_ROUTE_YIELD_PERCENT', 'COLLECTION_OWNER', 'EFFECT_ADJUST_PLAYER_INTERNATIONAL_TRADE_ROUTE_YIELD_MODIFIER');

INSERT INTO Requirements (RequirementId, RequirementType) VALUES
('CIVVI_WC_REQUIRES_INDUSTRIAL', 'REQUIREMENT_GAME_ERA_ATLEAST_EXPANSION');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
('CIVVI_WC_REQUIRES_INDUSTRIAL', 'EraType', 'ERA_INDUSTRIAL');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
('CIVVI_WC_FROM_INDUSTRIAL', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
('CIVVI_WC_FROM_INDUSTRIAL', 'CIVVI_WC_REQUIRES_INDUSTRIAL');

-- The pay by the tile counts foreign routes as well. Foreign routes carry no Production, so the long road to a
-- rival or a city-state cannot replace the road to your own distant city. Their other yields stay.
INSERT INTO Modifiers (ModifierId, ModifierType, OwnerRequirementSetId) VALUES
('CIVVI_WC_ROAD', 'MODIFIER_CIVVI_ROUTE_YIELD_PER_TILE', NULL),
('CIVVI_WC_ROAD_INDUSTRIAL', 'MODIFIER_CIVVI_ROUTE_YIELD_PER_TILE', 'CIVVI_WC_FROM_INDUSTRIAL'),
('CIVVI_WC_NO_FOREIGN_PRODUCTION', 'MODIFIER_CIVVI_FOREIGN_ROUTE_YIELD_PERCENT', NULL),
-- One extra trade route each at Foreign Trade, Medieval Faires and Colonialism.
('CIVVI_WC_CAPACITY_1', 'MODIFIER_PLAYER_ADJUST_TRADE_ROUTE_CAPACITY', NULL),
('CIVVI_WC_CAPACITY_2', 'MODIFIER_PLAYER_ADJUST_TRADE_ROUTE_CAPACITY', NULL),
('CIVVI_WC_CAPACITY_3', 'MODIFIER_PLAYER_ADJUST_TRADE_ROUTE_CAPACITY', NULL);
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('CIVVI_WC_ROAD', 'YieldType', 'YIELD_PRODUCTION'), ('CIVVI_WC_ROAD', 'Amount', '0.5'),
('CIVVI_WC_ROAD_INDUSTRIAL', 'YieldType', 'YIELD_PRODUCTION'), ('CIVVI_WC_ROAD_INDUSTRIAL', 'Amount', '0.5'),
('CIVVI_WC_NO_FOREIGN_PRODUCTION', 'YieldType', 'YIELD_PRODUCTION'), ('CIVVI_WC_NO_FOREIGN_PRODUCTION', 'Amount', '-100'),
('CIVVI_WC_CAPACITY_1', 'Amount', '1'), ('CIVVI_WC_CAPACITY_2', 'Amount', '1'), ('CIVVI_WC_CAPACITY_3', 'Amount', '1');
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES
('TRAIT_LEADER_MAJOR_CIV', 'CIVVI_WC_ROAD'),
('TRAIT_LEADER_MAJOR_CIV', 'CIVVI_WC_ROAD_INDUSTRIAL'),
('TRAIT_LEADER_MAJOR_CIV', 'CIVVI_WC_NO_FOREIGN_PRODUCTION');
INSERT INTO CivicModifiers (CivicType, ModifierId) VALUES
('CIVIC_FOREIGN_TRADE', 'CIVVI_WC_CAPACITY_1'),
('CIVIC_MEDIEVAL_FAIRES', 'CIVVI_WC_CAPACITY_2'),
('CIVIC_COLONIALISM', 'CIVVI_WC_CAPACITY_3');

-- Traders start at half cost and their cost rises half as much over the game.
UPDATE Units SET Cost = 20, CostProgressionParam1 = 200 WHERE UnitType = 'UNIT_TRADER';
