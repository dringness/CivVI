-- Raids: many small raids on the other human player should pay, and none of them should decide the game.
-- 1. Bounty. A unit of a human player that kills another human's unit outside its own borders earns Science and Culture
-- equal to the victim's strength. Online speed pays half: a Classical unit is worth about 12 to 18 of each. Kills at home
-- pay nothing, so sitting behind walls earns nothing, and computer players are worth nothing extra.
-- Light cavalry earns the Culture only: it already has the speed, the sight and the double plunder.
INSERT INTO Requirements (RequirementId, RequirementType, Inverse) VALUES
('CIVVI_RAIDS_HUMAN', 'REQUIREMENT_PLAYER_IS_HUMAN', 0),
('CIVVI_RAIDS_ENEMY_HUMAN', 'REQUIREMENT_COMBAT_OTHER_PLAYER_IS_HUMAN', 0),
('CIVVI_RAIDS_AWAY', 'REQUIREMENT_UNIT_IN_OWNER_TERRITORY', 1),
('CIVVI_RAIDS_NOT_LIGHT_CAVALRY', 'REQUIREMENT_UNIT_PROMOTION_CLASS_MATCHES', 1);
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
('CIVVI_RAIDS_NOT_LIGHT_CAVALRY', 'UnitPromotionClass', 'PROMOTION_CLASS_LIGHT_CAVALRY');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
('CIVVI_RAIDS_BY_HUMAN', 'REQUIREMENTSET_TEST_ALL'), ('CIVVI_RAIDS_BOUNTY_COUNTS', 'REQUIREMENTSET_TEST_ALL'),
('CIVVI_RAIDS_SCIENCE_COUNTS', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
('CIVVI_RAIDS_BY_HUMAN', 'CIVVI_RAIDS_HUMAN'),
('CIVVI_RAIDS_BOUNTY_COUNTS', 'CIVVI_RAIDS_ENEMY_HUMAN'), ('CIVVI_RAIDS_BOUNTY_COUNTS', 'CIVVI_RAIDS_AWAY'),
('CIVVI_RAIDS_SCIENCE_COUNTS', 'CIVVI_RAIDS_ENEMY_HUMAN'), ('CIVVI_RAIDS_SCIENCE_COUNTS', 'CIVVI_RAIDS_AWAY'),
('CIVVI_RAIDS_SCIENCE_COUNTS', 'CIVVI_RAIDS_NOT_LIGHT_CAVALRY');

INSERT INTO Modifiers (ModifierId, ModifierType, OwnerRequirementSetId, SubjectRequirementSetId) VALUES
('CIVVI_RAIDS_BOUNTY_SCIENCE', 'MODIFIER_PLAYER_UNITS_ADJUST_POST_COMBAT_YIELD', 'CIVVI_RAIDS_BY_HUMAN', 'CIVVI_RAIDS_SCIENCE_COUNTS'),
('CIVVI_RAIDS_BOUNTY_CULTURE', 'MODIFIER_PLAYER_UNITS_ADJUST_POST_COMBAT_YIELD', 'CIVVI_RAIDS_BY_HUMAN', 'CIVVI_RAIDS_BOUNTY_COUNTS');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('CIVVI_RAIDS_BOUNTY_SCIENCE', 'YieldType', 'YIELD_SCIENCE'), ('CIVVI_RAIDS_BOUNTY_SCIENCE', 'PercentDefeatedStrength', '100'),
('CIVVI_RAIDS_BOUNTY_CULTURE', 'YieldType', 'YIELD_CULTURE'), ('CIVVI_RAIDS_BOUNTY_CULTURE', 'PercentDefeatedStrength', '100');
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES
('TRAIT_LEADER_MAJOR_CIV', 'CIVVI_RAIDS_BOUNTY_SCIENCE'), ('TRAIT_LEADER_MAJOR_CIV', 'CIVVI_RAIDS_BOUNTY_CULTURE');

-- 2. Pillaging costs every unit 2 movement instead of 3, against anyone. A Horseman can ride 2 tiles and pillage, or pillage
-- twice on the spot. Units with 2 movement still spend all of it. The Depredation promotion keeps its price of 1, which is a
-- setting of its own. The size of a tile's payout belongs to the raiding player and cannot depend on the victim, so it stays.
UPDATE GlobalParameters SET Value = '2' WHERE Name = 'PILLAGE_MOVEMENT_COST';

-- 3. Fast recovery, for everyone. Repairs in a city cost 10% of the price instead of 25%, and Builders, who repair tiles
-- for free, carry one more charge. After a bad raid a city is whole again in about half the turns.
UPDATE GlobalParameters SET Value = '10' WHERE Name = 'PILLAGE_BUILDING_REPAIR_PERCENT';
UPDATE Units SET BuildCharges = BuildCharges + 1 WHERE UnitType = 'UNIT_BUILDER';
