-- Raids: many small raids on the other human player should pay, and none of them should decide the game.
-- 1. Bounty. A unit of a human player that kills another human's unit outside its own borders earns Science and Culture
-- equal to the victim's strength. Online speed pays half: a Classical unit is worth about 12 to 18 of each. Kills at home
-- pay nothing, so sitting behind walls earns nothing, and computer players are worth nothing extra.
INSERT INTO Requirements (RequirementId, RequirementType, Inverse) VALUES
('CIVVI_RAIDS_HUMAN', 'REQUIREMENT_PLAYER_IS_HUMAN', 0),
('CIVVI_RAIDS_ENEMY_HUMAN', 'REQUIREMENT_COMBAT_OTHER_PLAYER_IS_HUMAN', 0),
('CIVVI_RAIDS_AWAY', 'REQUIREMENT_UNIT_IN_OWNER_TERRITORY', 1),
('CIVVI_RAIDS_NEAR_CITY', 'REQUIREMENT_PLOT_ADJACENT_TO_OWNER', 0);
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
('CIVVI_RAIDS_NEAR_CITY', 'MinDistance', '0'), ('CIVVI_RAIDS_NEAR_CITY', 'MaxDistance', '3');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
('CIVVI_RAIDS_BY_HUMAN', 'REQUIREMENTSET_TEST_ALL'), ('CIVVI_RAIDS_BOUNTY_COUNTS', 'REQUIREMENTSET_TEST_ALL'),
('CIVVI_RAIDS_RAIDER_NEAR_CITY', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
('CIVVI_RAIDS_BY_HUMAN', 'CIVVI_RAIDS_HUMAN'),
('CIVVI_RAIDS_BOUNTY_COUNTS', 'CIVVI_RAIDS_ENEMY_HUMAN'), ('CIVVI_RAIDS_BOUNTY_COUNTS', 'CIVVI_RAIDS_AWAY'),
('CIVVI_RAIDS_RAIDER_NEAR_CITY', 'CIVVI_RAIDS_HUMAN'), ('CIVVI_RAIDS_RAIDER_NEAR_CITY', 'CIVVI_RAIDS_NEAR_CITY');

-- 2. Hit and run. Within 3 tiles of a human player's city, human light cavalry pillages for 1 movement instead of 3, so a
-- small party can burn a tile and still get away. The city hands out the ability, so it never helps against computer
-- players. The size of a tile's payout belongs to the raiding player and cannot depend on the victim, so it stays as it is.
INSERT INTO Types (Type, Kind) VALUES ('ABILITY_CIVVI_HIT_AND_RUN', 'KIND_ABILITY');
INSERT INTO TypeTags (Type, Tag) VALUES ('ABILITY_CIVVI_HIT_AND_RUN', 'CLASS_LIGHT_CAVALRY');
INSERT INTO UnitAbilities (UnitAbilityType, Name, Description, Inactive, Permanent) VALUES
('ABILITY_CIVVI_HIT_AND_RUN', 'LOC_ABILITY_CIVVI_HIT_AND_RUN_NAME', 'LOC_ABILITY_CIVVI_HIT_AND_RUN_DESCRIPTION', 1, 0);

INSERT INTO Modifiers (ModifierId, ModifierType, OwnerRequirementSetId, SubjectRequirementSetId) VALUES
('CIVVI_RAIDS_BOUNTY_SCIENCE', 'MODIFIER_PLAYER_UNITS_ADJUST_POST_COMBAT_YIELD', 'CIVVI_RAIDS_BY_HUMAN', 'CIVVI_RAIDS_BOUNTY_COUNTS'),
('CIVVI_RAIDS_BOUNTY_CULTURE', 'MODIFIER_PLAYER_UNITS_ADJUST_POST_COMBAT_YIELD', 'CIVVI_RAIDS_BY_HUMAN', 'CIVVI_RAIDS_BOUNTY_COUNTS'),
('CIVVI_RAIDS_CITIES_ARE_TARGETS', 'MODIFIER_PLAYER_CITIES_ATTACH_MODIFIER', 'CIVVI_RAIDS_BY_HUMAN', NULL),
('CIVVI_RAIDS_GRANT_HIT_AND_RUN', 'MODIFIER_ALL_UNITS_GRANT_ABILITY', NULL, 'CIVVI_RAIDS_RAIDER_NEAR_CITY'),
('CIVVI_RAIDS_FAST_PILLAGE', 'MODIFIER_PLAYER_UNIT_ADJUST_ADVANCED_PILLAGING', NULL, NULL);
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('CIVVI_RAIDS_BOUNTY_SCIENCE', 'YieldType', 'YIELD_SCIENCE'), ('CIVVI_RAIDS_BOUNTY_SCIENCE', 'PercentDefeatedStrength', '100'),
('CIVVI_RAIDS_BOUNTY_CULTURE', 'YieldType', 'YIELD_CULTURE'), ('CIVVI_RAIDS_BOUNTY_CULTURE', 'PercentDefeatedStrength', '100'),
('CIVVI_RAIDS_CITIES_ARE_TARGETS', 'ModifierId', 'CIVVI_RAIDS_GRANT_HIT_AND_RUN'),
('CIVVI_RAIDS_GRANT_HIT_AND_RUN', 'AbilityType', 'ABILITY_CIVVI_HIT_AND_RUN'),
('CIVVI_RAIDS_FAST_PILLAGE', 'UseAdvancedPillaging', '1');
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId) VALUES ('ABILITY_CIVVI_HIT_AND_RUN', 'CIVVI_RAIDS_FAST_PILLAGE');
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES
('TRAIT_LEADER_MAJOR_CIV', 'CIVVI_RAIDS_BOUNTY_SCIENCE'), ('TRAIT_LEADER_MAJOR_CIV', 'CIVVI_RAIDS_BOUNTY_CULTURE'),
('TRAIT_LEADER_MAJOR_CIV', 'CIVVI_RAIDS_CITIES_ARE_TARGETS');

-- 3. Fast recovery, for everyone. Repairs in a city cost 10% of the price instead of 25%, and Builders, who repair tiles
-- for free, carry one more charge. After a bad raid a city is whole again in about half the turns.
UPDATE GlobalParameters SET Value = '10' WHERE Name = 'PILLAGE_BUILDING_REPAIR_PERCENT';
UPDATE Units SET BuildCharges = BuildCharges + 1 WHERE UnitType = 'UNIT_BUILDER';
