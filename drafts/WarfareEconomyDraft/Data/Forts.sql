-- 11. Early Forts and Engineers: field works from the Classical Era.
-- Better Balanced Game already moves Military Engineers to Engineering and gives them 3 charges, but asks
-- only for a Barracks or Stable. Here they need an Armory again, and the Armory comes with the same tech.
UPDATE Buildings SET PrereqTech = 'TECH_ENGINEERING', PrereqCivic = NULL, Cost = 110 WHERE BuildingType = 'BUILDING_ARMORY';
UPDATE Units SET PrereqTech = 'TECH_ENGINEERING', PrereqCivic = NULL, Cost = 120 WHERE UnitType = 'UNIT_MILITARY_ENGINEER';
DELETE FROM Unit_BuildingPrereqs WHERE Unit = 'UNIT_MILITARY_ENGINEER';
INSERT INTO Unit_BuildingPrereqs (Unit, PrereqBuilding) VALUES ('UNIT_MILITARY_ENGINEER', 'BUILDING_ARMORY');

-- Forts come with Engineering. Forts and airstrips can already stand outside borders in the base game;
-- the last line only makes sure of it. Airstrips stay at Flight, and forts keep their terrain rules.
UPDATE Improvements SET PrereqTech = 'TECH_ENGINEERING', PrereqCivic = NULL WHERE ImprovementType = 'IMPROVEMENT_FORT';
UPDATE Improvements SET CanBuildOutsideTerritory = 1 WHERE ImprovementType IN ('IMPROVEMENT_FORT', 'IMPROVEMENT_AIRSTRIP');
