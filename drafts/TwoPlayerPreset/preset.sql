-- Lobby defaults for two rivals plus three computer players.
-- Runs after Better Balanced Game's own lobby file. The host can still change any setting.
-- Keep the numbers unquoted. The lobby compares a default with its list of choices by type,
-- so '3' does not match 3, and the lobby would silently pick the first choice instead.

-- Victories (Better Balanced Game)
UPDATE Parameters SET DefaultValue = 3 WHERE ParameterId = 'VictoryMasterSlider';      -- Requirements: Custom
UPDATE Parameters SET DefaultValue = 0 WHERE ParameterId = 'VictoryReligiousSetting';  -- Standard
UPDATE Parameters SET DefaultValue = 3 WHERE ParameterId = 'VictoryDiploSetting';      -- Off
UPDATE Parameters SET DefaultValue = 3 WHERE ParameterId = 'VictoryDominationSetting'; -- Territorial: Off, as in BBG Default
UPDATE Parameters SET DefaultValue = 0 WHERE ParameterId = 'VictoryConquestSetting';   -- On: every original capital
UPDATE Parameters SET DefaultValue = 2 WHERE ParameterId = 'VictoryCulturalSetting';   -- Earliest, as in BBG Default
UPDATE Parameters SET DefaultValue = 0 WHERE ParameterId = 'VictoryScienceSetting';    -- Standard
UPDATE Parameters SET DefaultValue = 0 WHERE ParameterId = 'VictoryScoreSetting';      -- Standard

-- Requirements: Custom also switches the turn limit to Custom, which is 500 turns unless set here.
UPDATE Parameters SET DefaultValue = 250 WHERE ParameterId = 'MaxTurns';

-- Barbarian Tribes: Standard. Better Balanced Game's default can desync after a save is loaded.
UPDATE Parameters SET DefaultValue = 0 WHERE ParameterId = 'BarbariansSetting';

-- Map size, players, speed and turn mode
UPDATE Parameters SET DefaultValue = 'MAPSIZE_SMALL' WHERE ParameterId = 'MapSize';
UPDATE MapSizes SET DefaultPlayers = 5 WHERE MapSizeType = 'MAPSIZE_SMALL' AND Domain IN ('StandardMapSizes', 'ExtraStandardMapSizes');
UPDATE Parameters SET DefaultValue = 'GAMESPEED_ONLINE' WHERE ConfigurationId = 'GAME_SPEED_TYPE';
UPDATE Parameters SET DefaultValue = 'TURNPHASE_DYNAMIC' WHERE ParameterId = 'TurnPhaseType';
