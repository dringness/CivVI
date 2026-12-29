-- One lobby option per group of changes. 1 = on (default), 0 = off.
-- Nuclear Weapons has three settings: 0 = the game's own behavior, 1 = build only (default),
-- 2 = retaliation (experimental).
-- Keep the numbers unquoted. AGENTS.md says why, under "How Civ VI mods work".
INSERT INTO DomainValues (Domain, Value, Name, Description, SortIndex) VALUES
('Civ2PSharperSwitch', 0, 'LOC_CIV2P_AI_OFF', 'LOC_CIV2P_AI_OFF', 10),
('Civ2PSharperSwitch', 1, 'LOC_CIV2P_AI_ON', 'LOC_CIV2P_AI_ON', 20),
('Civ2PSharperNukes', 0, 'LOC_CIV2P_AI_NUKES_STOCK', 'LOC_CIV2P_AI_NUKES_STOCK_DESC', 10),
('Civ2PSharperNukes', 1, 'LOC_CIV2P_AI_NUKES_BUILD', 'LOC_CIV2P_AI_NUKES_BUILD_DESC', 20),
('Civ2PSharperNukes', 2, 'LOC_CIV2P_AI_NUKES_RETALIATE', 'LOC_CIV2P_AI_NUKES_RETALIATE_DESC', 30);
INSERT INTO Parameters (ParameterId, Name, Description, Domain, DefaultValue, ConfigurationGroup, ConfigurationId, GroupId, SortIndex) VALUES
('CIV2P_AI_CORE', 'LOC_CIV2P_AI_CORE_NAME', 'LOC_CIV2P_AI_CORE_DESC', 'Civ2PSharperSwitch', 1, 'Game', 'CIV2P_AI_CORE', 'GameOptions', 920),
('CIV2P_AI_AIR', 'LOC_CIV2P_AI_AIR_NAME', 'LOC_CIV2P_AI_AIR_DESC', 'Civ2PSharperSwitch', 1, 'Game', 'CIV2P_AI_AIR', 'GameOptions', 921),
('CIV2P_AI_SCOUTING', 'LOC_CIV2P_AI_SCOUTING_NAME', 'LOC_CIV2P_AI_SCOUTING_DESC', 'Civ2PSharperSwitch', 1, 'Game', 'CIV2P_AI_SCOUTING', 'GameOptions', 922),
('CIV2P_AI_DIPLOMACY', 'LOC_CIV2P_AI_DIPLOMACY_NAME', 'LOC_CIV2P_AI_DIPLOMACY_DESC', 'Civ2PSharperSwitch', 1, 'Game', 'CIV2P_AI_DIPLOMACY', 'GameOptions', 923),
('CIV2P_AI_ATTACK', 'LOC_CIV2P_AI_ATTACK_NAME', 'LOC_CIV2P_AI_ATTACK_DESC', 'Civ2PSharperSwitch', 1, 'Game', 'CIV2P_AI_ATTACK', 'GameOptions', 924),
('CIV2P_AI_NUKES', 'LOC_CIV2P_AI_NUKES_NAME', 'LOC_CIV2P_AI_NUKES_DESC', 'Civ2PSharperNukes', 1, 'Game', 'CIV2P_AI_NUKES', 'GameOptions', 925);
