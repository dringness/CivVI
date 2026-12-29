-- 23. Hidden in the trees: outside its own land, an infantry or spear unit in Woods or Rainforest is hidden until an enemy is next
-- to it. Scouts and later recon units spot it from further away. No attack bonus: choosing the moment is the bonus.
-- This rule stands alone. Taking its action out of the .modinfo removes it and nothing else.
-- It joins two things the game does, but never together: a submarine is hidden the same way, and Vietnam's units get their
-- strength in the same places (in woods, outside their own land).

INSERT INTO Types (Type, Kind) VALUES ('ABILITY_CIVVI_IN_THE_TREES', 'KIND_ABILITY');
INSERT INTO Tags (Tag, Vocabulary) VALUES ('CLASS_CIVVI_HIDES_IN_TREES', 'ABILITY_CLASS');
-- Who hides: foot soldiers of every era. Archers, cavalry, siege, Medics and Supply Columns stay visible, so a lone Supply
-- Column near a forest is a clue, or bait. The Militia stays home, and Mechanized Infantry comes in vehicles.
INSERT INTO TypeTags (Type, Tag) VALUES ('ABILITY_CIVVI_IN_THE_TREES', 'CLASS_CIVVI_HIDES_IN_TREES');
INSERT INTO TypeTags (Type, Tag)
SELECT UnitType, 'CLASS_CIVVI_HIDES_IN_TREES' FROM Units
WHERE PromotionClass IN ('PROMOTION_CLASS_MELEE', 'PROMOTION_CLASS_ANTI_CAVALRY', 'PROMOTION_CLASS_MONK', 'PROMOTION_CLASS_NIHANG')
  AND UnitType NOT IN ('UNIT_CIVVI_MILITIA', 'UNIT_MECHANIZED_INFANTRY');

-- Where: in woods or rainforest, outside your own borders. In your own land the trees hide nobody, so this never helps a turtle.
-- One bonus for each kind of trees, with two plain questions. A set of questions inside another one is a set more that can fail.
INSERT INTO Requirements (RequirementId, RequirementType, Inverse) VALUES
('CIVVI_TREES_WOODS', 'REQUIREMENT_PLOT_FEATURE_TYPE_MATCHES', 0),
('CIVVI_TREES_RAINFOREST', 'REQUIREMENT_PLOT_FEATURE_TYPE_MATCHES', 0),
('CIVVI_TREES_NOT_OWN_LAND', 'REQUIREMENT_UNIT_IN_OWNER_TERRITORY', 1);
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
('CIVVI_TREES_WOODS', 'FeatureType', 'FEATURE_FOREST'),
('CIVVI_TREES_RAINFOREST', 'FeatureType', 'FEATURE_JUNGLE');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
('CIVVI_TREES_IN_WOODS', 'REQUIREMENTSET_TEST_ALL'), ('CIVVI_TREES_IN_RAINFOREST', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
('CIVVI_TREES_IN_WOODS', 'CIVVI_TREES_WOODS'), ('CIVVI_TREES_IN_WOODS', 'CIVVI_TREES_NOT_OWN_LAND'),
('CIVVI_TREES_IN_RAINFOREST', 'CIVVI_TREES_RAINFOREST'), ('CIVVI_TREES_IN_RAINFOREST', 'CIVVI_TREES_NOT_OWN_LAND');

INSERT INTO UnitAbilities (UnitAbilityType, Name, Description, Inactive, Permanent) VALUES
('ABILITY_CIVVI_IN_THE_TREES', 'LOC_ABILITY_CIVVI_IN_THE_TREES_NAME', 'LOC_ABILITY_CIVVI_IN_THE_TREES_DESCRIPTION', 1, 1);
INSERT INTO Modifiers (ModifierId, ModifierType, Permanent, SubjectRequirementSetId) VALUES
('CIVVI_TREES_GRANT', 'MODIFIER_PLAYER_UNITS_GRANT_ABILITY', 1, NULL),
('CIVVI_TREES_HIDDEN_WOODS', 'MODIFIER_PLAYER_UNIT_ADJUST_HIDDEN_VISIBILITY', 0, 'CIVVI_TREES_IN_WOODS'),
('CIVVI_TREES_HIDDEN_RAINFOREST', 'MODIFIER_PLAYER_UNIT_ADJUST_HIDDEN_VISIBILITY', 0, 'CIVVI_TREES_IN_RAINFOREST');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('CIVVI_TREES_GRANT', 'AbilityType', 'ABILITY_CIVVI_IN_THE_TREES'),
('CIVVI_TREES_HIDDEN_WOODS', 'Hidden', '1'), ('CIVVI_TREES_HIDDEN_RAINFOREST', 'Hidden', '1');
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId) VALUES
('ABILITY_CIVVI_IN_THE_TREES', 'CIVVI_TREES_HIDDEN_WOODS'), ('ABILITY_CIVVI_IN_THE_TREES', 'CIVVI_TREES_HIDDEN_RAINFOREST');
-- Every full civilization, computer players included: no question of who is human, so nothing changes when a computer takes a
-- seat. Barbarians and city-states never hide, because invisible barbarians would undo their weakening.
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES ('TRAIT_LEADER_MAJOR_CIV', 'CIVVI_TREES_GRANT');

-- Who spots them: the game lets only the Scout see hidden units. Its successors and unique versions now do as well.
INSERT OR IGNORE INTO TypeTags (Type, Tag)
SELECT UnitType, 'CLASS_REVEAL_STEALTH' FROM Units WHERE PromotionClass = 'PROMOTION_CLASS_RECON';
