-- 4. Supply lines: land units of human players heal 5 less a turn in enemy territory,
-- which cancels the free healing. Computer players keep it, so their invasions do not weaken.
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
('CIVVI_REQUIRES_HUMAN', 'REQUIREMENT_PLAYER_IS_HUMAN'),
('CIVVI_REQUIRES_LAND_UNIT', 'REQUIREMENT_UNIT_DOMAIN_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
('CIVVI_REQUIRES_LAND_UNIT', 'UnitDomain', 'DOMAIN_LAND');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
('CIVVI_IS_HUMAN', 'REQUIREMENTSET_TEST_ALL'), ('CIVVI_IS_LAND_UNIT', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
('CIVVI_IS_HUMAN', 'CIVVI_REQUIRES_HUMAN'), ('CIVVI_IS_LAND_UNIT', 'CIVVI_REQUIRES_LAND_UNIT');
INSERT INTO Modifiers (ModifierId, ModifierType, OwnerRequirementSetId, SubjectRequirementSetId) VALUES
('CIVVI_NO_ENEMY_LAND_HEAL', 'MODIFIER_PLAYER_UNITS_ADJUST_HEAL_PER_TURN', 'CIVVI_IS_HUMAN', 'CIVVI_IS_LAND_UNIT');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('CIVVI_NO_ENEMY_LAND_HEAL', 'Type', 'ENEMY'), ('CIVVI_NO_ENEMY_LAND_HEAL', 'Amount', '-5');
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES
('TRAIT_LEADER_MAJOR_CIV', 'CIVVI_NO_ENEMY_LAND_HEAL');
