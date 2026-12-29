-- What both players start with. Loaded only on the Border War map, after every other mod.
-- A unit that does not exist, because its mod or option is off, is skipped.

CREATE TABLE CivviStart (Era TEXT NOT NULL, Unit TEXT NOT NULL, Quantity INTEGER NOT NULL, OnStartTile INTEGER NOT NULL);
INSERT INTO CivviStart (Era, Unit, Quantity, OnStartTile) VALUES
-- Medieval start: the early rules.
('ERA_MEDIEVAL', 'UNIT_SETTLER', 2, 1), ('ERA_MEDIEVAL', 'UNIT_BUILDER', 2, 1),
('ERA_MEDIEVAL', 'UNIT_CIVVI_COMMANDER', 1, 0), ('ERA_MEDIEVAL', 'UNIT_CIVVI_SUPPLY_WAGON', 2, 0),
('ERA_MEDIEVAL', 'UNIT_MEDIC', 1, 0), ('ERA_MEDIEVAL', 'UNIT_MILITARY_ENGINEER', 1, 0),
('ERA_MEDIEVAL', 'UNIT_BATTERING_RAM', 1, 0), ('ERA_MEDIEVAL', 'UNIT_SCOUT', 1, 0),
('ERA_MEDIEVAL', 'UNIT_HORSEMAN', 2, 0), ('ERA_MEDIEVAL', 'UNIT_SWORDSMAN', 2, 0),
('ERA_MEDIEVAL', 'UNIT_SPEARMAN', 1, 0), ('ERA_MEDIEVAL', 'UNIT_ARCHER', 1, 0),
('ERA_MEDIEVAL', 'UNIT_CATAPULT', 1, 0),
-- Information start: airlift, radar, corps and armies, and the late versions of the rest.
-- Three AT Crews make a corps and then an army.
('ERA_INFORMATION', 'UNIT_SETTLER', 2, 1), ('ERA_INFORMATION', 'UNIT_BUILDER', 3, 1),
('ERA_INFORMATION', 'UNIT_CIVVI_COMMANDER', 1, 0), ('ERA_INFORMATION', 'UNIT_CIVVI_SUPPLY_WAGON', 2, 0),
('ERA_INFORMATION', 'UNIT_MEDIC', 1, 0), ('ERA_INFORMATION', 'UNIT_MILITARY_ENGINEER', 1, 0),
('ERA_INFORMATION', 'UNIT_AT_CREW', 3, 0), ('ERA_INFORMATION', 'UNIT_TANK', 1, 0),
('ERA_INFORMATION', 'UNIT_ARTILLERY', 1, 0), ('ERA_INFORMATION', 'UNIT_ANTIAIR_GUN', 1, 0);

-- The game's own rows go, including the computer's extra units, so both sides are equal.
-- The free Trader for a new city stays.
DELETE FROM MajorStartingUnits WHERE Era IN (SELECT Era FROM CivviStart) AND Unit <> 'UNIT_TRADER';
INSERT INTO MajorStartingUnits (Unit, Era, Quantity, NotStartTile)
SELECT s.Unit, s.Era, s.Quantity, 1 - s.OnStartTile FROM CivviStart s JOIN Units u ON u.UnitType = s.Unit;
DROP TABLE CivviStart;

-- Gold to buy what is missing: a ship for the lake beside the capital, a second Trader, another Supply Column.
-- Ships are bought, because we don't know where the game puts a starting unit that needs water.
-- Larger cities and more tiles, so the capital can build and its borders cover the ready-made farms and mines.
UPDATE StartEras SET Gold = 2000, Tiles = 8, StartingPopulationCapital = 7, StartingPopulationOtherCities = 5,
  StartingHousingCapital = 6, StartingAmenitiesCapital = 4, StartingHousingOtherCities = 5, StartingAmenitiesOtherCities = 3
WHERE EraType = 'ERA_MEDIEVAL';
UPDATE StartEras SET Gold = 8000, Tiles = 8 WHERE EraType = 'ERA_INFORMATION';

-- Free buildings. An Encampment comes with its Barracks and Armory, so Commanders and engineers can be trained.
-- An Aerodrome comes with its Hangar and Airport, for airlift. City walls give rams and siege units a target.
CREATE TABLE CivviFree (Era TEXT NOT NULL, Building TEXT NOT NULL, District TEXT NOT NULL);
INSERT INTO CivviFree (Era, Building, District) VALUES
('ERA_MEDIEVAL', 'BUILDING_WALLS', 'DISTRICT_CITY_CENTER'),
('ERA_MEDIEVAL', 'BUILDING_BARRACKS', 'DISTRICT_ENCAMPMENT'), ('ERA_MEDIEVAL', 'BUILDING_ARMORY', 'DISTRICT_ENCAMPMENT'),
('ERA_INFORMATION', 'BUILDING_BARRACKS', 'DISTRICT_ENCAMPMENT'), ('ERA_INFORMATION', 'BUILDING_ARMORY', 'DISTRICT_ENCAMPMENT'),
('ERA_INFORMATION', 'BUILDING_HANGAR', 'DISTRICT_AERODROME'), ('ERA_INFORMATION', 'BUILDING_AIRPORT', 'DISTRICT_AERODROME');
INSERT INTO StartingBuildings (Building, Era, District)
SELECT f.Building, f.Era, f.District FROM CivviFree f WHERE NOT EXISTS
  (SELECT 1 FROM StartingBuildings b WHERE b.Building = f.Building AND b.Era = f.Era AND b.MinorOnly = 0 AND b.MinDifficulty IS NULL);
DROP TABLE CivviFree;
