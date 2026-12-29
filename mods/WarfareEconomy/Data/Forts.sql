-- 11. Early Forts and Engineers: field works from the start of the Classical Era.
-- Better Balanced Game already moves Military Engineers to Engineering and gives them 3 charges, but asks
-- only for a Barracks or Stable. Here they need an Armory again, and the Armory comes with the same tech.
UPDATE Buildings SET PrereqTech = 'TECH_ENGINEERING', PrereqCivic = NULL, Cost = 110 WHERE BuildingType = 'BUILDING_ARMORY';
UPDATE Units SET PrereqTech = 'TECH_ENGINEERING', PrereqCivic = NULL, Cost = 120 WHERE UnitType = 'UNIT_MILITARY_ENGINEER';
DELETE FROM Unit_BuildingPrereqs WHERE Unit = 'UNIT_MILITARY_ENGINEER';
INSERT INTO Unit_BuildingPrereqs (Unit, PrereqBuilding) VALUES ('UNIT_MILITARY_ENGINEER', 'BUILDING_ARMORY');

-- Forts come with Masonry, and Builders can raise them too, so a forward base is one Builder charge away. Forts and airstrips
-- can already stand outside borders in the base game; the second line only makes sure of it. Airstrips stay at Flight and with
-- the Engineer, and forts keep their terrain rules. Two forts cannot touch, so they never close off the middle of the map.
UPDATE Improvements SET PrereqTech = 'TECH_MASONRY', PrereqCivic = NULL, SameAdjacentValid = 0 WHERE ImprovementType = 'IMPROVEMENT_FORT';
UPDATE Improvements SET CanBuildOutsideTerritory = 1 WHERE ImprovementType IN ('IMPROVEMENT_FORT', 'IMPROVEMENT_AIRSTRIP');
INSERT OR IGNORE INTO Improvement_ValidBuildUnits (ImprovementType, UnitType) VALUES ('IMPROVEMENT_FORT', 'UNIT_BUILDER');
-- A fort is for war: without the 1 Production and 1 Gold that Better Balanced Game adds, it never replaces a farm or a mine.
DELETE FROM Improvement_YieldChanges WHERE ImprovementType = 'IMPROVEMENT_FORT';
