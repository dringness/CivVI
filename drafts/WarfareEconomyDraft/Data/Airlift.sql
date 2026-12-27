-- 1. Airlift with Advanced Flight. Both cities still need an Airport.
UPDATE UnitCommands SET PrereqTech='TECH_ADVANCED_FLIGHT', PrereqCivic=NULL
WHERE CommandType='UNITCOMMAND_AIRLIFT';
