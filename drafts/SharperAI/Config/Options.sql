-- One lobby option per group of changes. 1 = on (default), 0 = off.
INSERT INTO DomainValues (Domain, Value, Name, Description, SortIndex) VALUES
('Civ2PSharperSwitch', '0', 'LOC_CIV2P_AI_OFF', 'LOC_CIV2P_AI_OFF', 10),
('Civ2PSharperSwitch', '1', 'LOC_CIV2P_AI_ON', 'LOC_CIV2P_AI_ON', 20);
INSERT INTO Parameters (ParameterId, Name, Description, Domain, DefaultValue, ConfigurationGroup, ConfigurationId, GroupId, SortIndex) VALUES
('CIV2P_AI_CORE', 'LOC_CIV2P_AI_CORE_NAME', 'LOC_CIV2P_AI_CORE_DESC', 'Civ2PSharperSwitch', '1', 'Game', 'CIV2P_AI_CORE', 'GameOptions', 920),
('CIV2P_AI_AIR', 'LOC_CIV2P_AI_AIR_NAME', 'LOC_CIV2P_AI_AIR_DESC', 'Civ2PSharperSwitch', '1', 'Game', 'CIV2P_AI_AIR', 'GameOptions', 921),
('CIV2P_AI_NUKES', 'LOC_CIV2P_AI_NUKES_NAME', 'LOC_CIV2P_AI_NUKES_DESC', 'Civ2PSharperSwitch', '1', 'Game', 'CIV2P_AI_NUKES', 'GameOptions', 922),
('CIV2P_AI_SCOUTING', 'LOC_CIV2P_AI_SCOUTING_NAME', 'LOC_CIV2P_AI_SCOUTING_DESC', 'Civ2PSharperSwitch', '1', 'Game', 'CIV2P_AI_SCOUTING', 'GameOptions', 923),
('CIV2P_AI_DIPLOMACY', 'LOC_CIV2P_AI_DIPLOMACY_NAME', 'LOC_CIV2P_AI_DIPLOMACY_DESC', 'Civ2PSharperSwitch', '1', 'Game', 'CIV2P_AI_DIPLOMACY', 'GameOptions', 924);
