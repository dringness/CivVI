-- 2. Radar: with Radio, anti-air units, warships and carriers see 2 tiles further.
INSERT INTO Tags (Tag, Vocabulary) VALUES ('CLASS_CIVVI_RADAR', 'ABILITY_CLASS');
INSERT INTO Types (Type, Kind) VALUES ('ABILITY_CIVVI_RADAR', 'KIND_ABILITY');
INSERT INTO TypeTags (Type, Tag) VALUES ('ABILITY_CIVVI_RADAR', 'CLASS_CIVVI_RADAR');
INSERT INTO TypeTags (Type, Tag)
SELECT UnitType, 'CLASS_CIVVI_RADAR' FROM Units WHERE UnitType IN
('UNIT_BATTLESHIP', 'UNIT_BRAZILIAN_MINAS_GERAES', 'UNIT_DESTROYER', 'UNIT_MISSILE_CRUISER',
 'UNIT_AIRCRAFT_CARRIER', 'UNIT_ANTIAIR_GUN', 'UNIT_MOBILE_SAM');
INSERT INTO UnitAbilities (UnitAbilityType, Name, Description) VALUES
('ABILITY_CIVVI_RADAR', 'LOC_ABILITY_CIVVI_RADAR_NAME', 'LOC_ABILITY_CIVVI_RADAR_DESCRIPTION');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
('CIVVI_REQUIRES_RADIO', 'REQUIREMENT_PLAYER_HAS_TECHNOLOGY');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
('CIVVI_REQUIRES_RADIO', 'TechnologyType', 'TECH_RADIO');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
('CIVVI_HAS_RADIO', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
('CIVVI_HAS_RADIO', 'CIVVI_REQUIRES_RADIO');
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
('CIVVI_RADAR_SIGHT', 'MODIFIER_PLAYER_UNIT_ADJUST_SIGHT', 'CIVVI_HAS_RADIO');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES ('CIVVI_RADAR_SIGHT', 'Amount', '2');
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId) VALUES
('ABILITY_CIVVI_RADAR', 'CIVVI_RADAR_SIGHT');
-- Carriers and Missile Cruisers also detect submarines, as Destroyers already do.
INSERT OR IGNORE INTO TypeTags (Type, Tag) VALUES
('UNIT_AIRCRAFT_CARRIER', 'CLASS_REVEAL_STEALTH'), ('UNIT_MISSILE_CRUISER', 'CLASS_REVEAL_STEALTH');
