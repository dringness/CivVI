-- One lobby option per mechanic. 1 = on, 0 = off.
INSERT INTO DomainValues (Domain, Value, Name, Description, SortIndex) VALUES
('CivviWarfareSwitch', '0', 'LOC_CIVVI_WE_OFF', 'LOC_CIVVI_WE_OFF', 10),
('CivviWarfareSwitch', '1', 'LOC_CIVVI_WE_ON', 'LOC_CIVVI_WE_ON', 20);
INSERT INTO Parameters (ParameterId, Name, Description, Domain, DefaultValue, ConfigurationGroup, ConfigurationId, GroupId, SortIndex) VALUES
('CIVVI_WE_AIRLIFT', 'LOC_CIVVI_WE_AIRLIFT_NAME', 'LOC_CIVVI_WE_AIRLIFT_DESC', 'CivviWarfareSwitch', '1', 'Game', 'CIVVI_WE_AIRLIFT', 'GameOptions', 900),
('CIVVI_WE_RADAR', 'LOC_CIVVI_WE_RADAR_NAME', 'LOC_CIVVI_WE_RADAR_DESC', 'CivviWarfareSwitch', '1', 'Game', 'CIVVI_WE_RADAR', 'GameOptions', 901),
('CIVVI_WE_MERGING', 'LOC_CIVVI_WE_MERGING_NAME', 'LOC_CIVVI_WE_MERGING_DESC', 'CivviWarfareSwitch', '1', 'Game', 'CIVVI_WE_MERGING', 'GameOptions', 902),
('CIVVI_WE_SUPPLY', 'LOC_CIVVI_WE_SUPPLY_NAME', 'LOC_CIVVI_WE_SUPPLY_DESC', 'CivviWarfareSwitch', '1', 'Game', 'CIVVI_WE_SUPPLY', 'GameOptions', 903),
('CIVVI_WE_RAIDING', 'LOC_CIVVI_WE_RAIDING_NAME', 'LOC_CIVVI_WE_RAIDING_DESC', 'CivviWarfareSwitch', '1', 'Game', 'CIVVI_WE_RAIDING', 'GameOptions', 904),
('CIVVI_WE_BRIDGES', 'LOC_CIVVI_WE_BRIDGES_NAME', 'LOC_CIVVI_WE_BRIDGES_DESC', 'CivviWarfareSwitch', '1', 'Game', 'CIVVI_WE_BRIDGES', 'GameOptions', 905),
('CIVVI_WE_MEDICS', 'LOC_CIVVI_WE_MEDICS_NAME', 'LOC_CIVVI_WE_MEDICS_DESC', 'CivviWarfareSwitch', '1', 'Game', 'CIVVI_WE_MEDICS', 'GameOptions', 906),
('CIVVI_WE_PILLAGE', 'LOC_CIVVI_WE_PILLAGE_NAME', 'LOC_CIVVI_WE_PILLAGE_DESC', 'CivviWarfareSwitch', '1', 'Game', 'CIVVI_WE_PILLAGE', 'GameOptions', 907),
-- Off by default: the only option that runs a script.
('CIVVI_WE_MEDIC_DAMAGE', 'LOC_CIVVI_WE_MEDIC_DAMAGE_NAME', 'LOC_CIVVI_WE_MEDIC_DAMAGE_DESC', 'CivviWarfareSwitch', '0', 'Game', 'CIVVI_WE_MEDIC_DAMAGE', 'GameOptions', 908);
