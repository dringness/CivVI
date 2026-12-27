-- 3. Safe stacking: merge two units at Exploration, three at Scorched Earth.
UPDATE UnitCommands SET PrereqCivic='CIVIC_EXPLORATION' WHERE CommandType='UNITCOMMAND_FORM_CORPS';
UPDATE UnitCommands SET PrereqCivic='CIVIC_SCORCHED_EARTH' WHERE CommandType='UNITCOMMAND_FORM_ARMY';
