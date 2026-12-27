-- 6. Pontoon bridges: a water improvement built by Military Engineers, one charge per tile, also outside borders.
-- Ships should still sail through. Land units still embark on the bridge tile, but pay no embark or disembark cost.
INSERT INTO Types (Type, Kind) VALUES ('IMPROVEMENT_CIVVI_PONTOON_BRIDGE', 'KIND_IMPROVEMENT');
INSERT INTO Improvements (ImprovementType, Name, Description, Icon, PrereqTech, Buildable, PlunderType,
  CanBuildOutsideTerritory, Domain, Workable) VALUES
('IMPROVEMENT_CIVVI_PONTOON_BRIDGE', 'LOC_IMPROVEMENT_CIVVI_PONTOON_BRIDGE_NAME',
 'LOC_IMPROVEMENT_CIVVI_PONTOON_BRIDGE_DESCRIPTION', 'ICON_IMPROVEMENT_FORT', 'TECH_MILITARY_ENGINEERING', 1,
 'NO_PLUNDER', 1, 'DOMAIN_SEA', 0);
INSERT INTO Improvement_ValidTerrains (ImprovementType, TerrainType) VALUES
('IMPROVEMENT_CIVVI_PONTOON_BRIDGE', 'TERRAIN_COAST');
INSERT INTO Improvement_ValidBuildUnits (ImprovementType, UnitType) VALUES
('IMPROVEMENT_CIVVI_PONTOON_BRIDGE', 'UNIT_MILITARY_ENGINEER');
-- Any player's land unit on or next to a bridge crosses the shore freely, cliffs included.
-- Same pattern as Better Balanced Game's Golden Gate Bridge cliff fix.
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
('CIVVI_REQUIRES_NEAR_BRIDGE', 'REQUIREMENT_PLOT_ADJACENT_IMPROVEMENT_TYPE_MATCHES'),
('CIVVI_REQUIRES_BRIDGE_LAND_UNIT', 'REQUIREMENT_UNIT_DOMAIN_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
('CIVVI_REQUIRES_NEAR_BRIDGE', 'ImprovementType', 'IMPROVEMENT_CIVVI_PONTOON_BRIDGE'),
('CIVVI_REQUIRES_NEAR_BRIDGE', 'MinRange', '0'), ('CIVVI_REQUIRES_NEAR_BRIDGE', 'MaxRange', '1'),
('CIVVI_REQUIRES_BRIDGE_LAND_UNIT', 'UnitDomain', 'DOMAIN_LAND');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
('CIVVI_LAND_UNIT_NEAR_BRIDGE', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
('CIVVI_LAND_UNIT_NEAR_BRIDGE', 'CIVVI_REQUIRES_NEAR_BRIDGE'),
('CIVVI_LAND_UNIT_NEAR_BRIDGE', 'CIVVI_REQUIRES_BRIDGE_LAND_UNIT');
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
('CIVVI_BRIDGE_SHORES', 'MODIFIER_ALL_UNITS_ATTACH_MODIFIER', 'CIVVI_LAND_UNIT_NEAR_BRIDGE'),
('CIVVI_BRIDGE_CLIFFS', 'MODIFIER_ALL_UNITS_ATTACH_MODIFIER', 'CIVVI_LAND_UNIT_NEAR_BRIDGE');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('CIVVI_BRIDGE_SHORES', 'ModifierId', 'AMPHIBIOUS_BONUS_IGNORE_SHORES'),
('CIVVI_BRIDGE_CLIFFS', 'ModifierId', 'COMMANDO_BONUS_IGNORE_CLIFF_WALLS');
INSERT INTO GameModifiers (ModifierId) VALUES ('CIVVI_BRIDGE_SHORES'), ('CIVVI_BRIDGE_CLIFFS');
