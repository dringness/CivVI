-- Four lobby options, each covering several rules. 1 = on, 0 = off.
-- Keep the numbers unquoted. AGENTS.md says why, under "How Civ VI mods work".
INSERT INTO DomainValues (Domain, Value, Name, Description, SortIndex) VALUES
('CivviWarfareSwitch', 0, 'LOC_CIVVI_WE_OFF', 'LOC_CIVVI_WE_OFF', 10),
('CivviWarfareSwitch', 1, 'LOC_CIVVI_WE_ON', 'LOC_CIVVI_WE_ON', 20);
INSERT INTO Parameters (ParameterId, Name, Description, Domain, DefaultValue, ConfigurationGroup, ConfigurationId, GroupId, SortIndex) VALUES
('CIVVI_WE_LOGISTICS', 'LOC_CIVVI_WE_LOGISTICS_NAME', 'LOC_CIVVI_WE_LOGISTICS_DESC', 'CivviWarfareSwitch', 1, 'Game', 'CIVVI_WE_LOGISTICS', 'GameOptions', 900),
('CIVVI_WE_TRADE', 'LOC_CIVVI_WE_TRADE_NAME', 'LOC_CIVVI_WE_TRADE_DESC', 'CivviWarfareSwitch', 1, 'Game', 'CIVVI_WE_TRADE', 'GameOptions', 901),
('CIVVI_WE_COMBAT', 'LOC_CIVVI_WE_COMBAT_NAME', 'LOC_CIVVI_WE_COMBAT_DESC', 'CivviWarfareSwitch', 1, 'Game', 'CIVVI_WE_COMBAT', 'GameOptions', 902),
('CIVVI_WE_LATE_GAME', 'LOC_CIVVI_WE_LATE_GAME_NAME', 'LOC_CIVVI_WE_LATE_GAME_DESC', 'CivviWarfareSwitch', 1, 'Game', 'CIVVI_WE_LATE_GAME', 'GameOptions', 903);
