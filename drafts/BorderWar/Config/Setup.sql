-- Adds the Border War map to game setup.
INSERT INTO Maps (Domain, File, Name, Description, Image, DisableWorldWrap, SortIndex) VALUES
('Maps:Expansion2Maps', 'CivviBorderWar.lua', 'LOC_CIVVI_BW_NAME', 'LOC_CIVVI_BW_DESCRIPTION', 'Map_Pangaea', 1, 6);

-- One size, for two players and no city-states.
INSERT INTO MapSizes (Domain, MapSizeType, Name, Description, MinPlayers, MaxPlayers, DefaultPlayers,
  MinCityStates, MaxCityStates, DefaultCityStates, SortIndex) VALUES
('CivviBorderWar.lua', 'MAPSIZE_DUEL', 'LOC_MAPSIZE_DUEL_NAME', 'LOC_MAPSIZE_DUEL_DESCRIPTION', 2, 2, 2, 0, 0, 0, 10);
INSERT INTO MapDomainOverrides (Map, ParameterId, Domain) VALUES
('CivviBorderWar.lua', 'MapSize', 'CivviBorderWar.lua');

-- Picking the map also picks the Medieval start. The host can still change it, to Information for the late army.
INSERT INTO ConfigurationUpdates (SourceGroup, SourceId, SourceValue, TargetGroup, TargetId, TargetValue, Hash) VALUES
('Map', 'MAP_SCRIPT', 'CivviBorderWar.lua', 'Game', 'GAME_START_ERA', 'ERA_MEDIEVAL', 1);

-- Off by default: the first version of these tiles crashed the game, see AGENTS.md. Turn it on by default once they have loaded.
INSERT INTO DomainValues (Domain, Value, Name, Description, SortIndex) VALUES
('CivviReadyTiles', 1, 'LOC_CIVVI_BW_TILES_ON', 'LOC_CIVVI_BW_TILES_ON_DESC', 10),
('CivviReadyTiles', 0, 'LOC_CIVVI_BW_TILES_OFF', 'LOC_CIVVI_BW_TILES_OFF_DESC', 20);
INSERT INTO Parameters (Key1, Key2, ParameterId, Name, Description, Domain, DefaultValue,
  ConfigurationGroup, ConfigurationId, GroupId, SortIndex) VALUES
('Map', 'CivviBorderWar.lua', 'CivviReadyTiles', 'LOC_CIVVI_BW_TILES_NAME', 'LOC_CIVVI_BW_TILES_DESC', 'CivviReadyTiles', 0,
  'Map', 'CivviReadyTiles', 'MapOptions', 226);
