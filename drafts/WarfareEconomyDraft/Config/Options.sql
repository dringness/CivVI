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
('CIVVI_WE_CARAVANS', 'LOC_CIVVI_WE_CARAVANS_NAME', 'LOC_CIVVI_WE_CARAVANS_DESC', 'CivviWarfareSwitch', '1', 'Game', 'CIVVI_WE_CARAVANS', 'GameOptions', 908),
('CIVVI_WE_ORE', 'LOC_CIVVI_WE_ORE_NAME', 'LOC_CIVVI_WE_ORE_DESC', 'CivviWarfareSwitch', '1', 'Game', 'CIVVI_WE_ORE', 'GameOptions', 909),
('CIVVI_WE_FORTS', 'LOC_CIVVI_WE_FORTS_NAME', 'LOC_CIVVI_WE_FORTS_DESC', 'CivviWarfareSwitch', '1', 'Game', 'CIVVI_WE_FORTS', 'GameOptions', 910),
('CIVVI_WE_FLANKING', 'LOC_CIVVI_WE_FLANKING_NAME', 'LOC_CIVVI_WE_FLANKING_DESC', 'CivviWarfareSwitch', '1', 'Game', 'CIVVI_WE_FLANKING', 'GameOptions', 911),
('CIVVI_WE_SCOUTS', 'LOC_CIVVI_WE_SCOUTS_NAME', 'LOC_CIVVI_WE_SCOUTS_DESC', 'CivviWarfareSwitch', '1', 'Game', 'CIVVI_WE_SCOUTS', 'GameOptions', 912),
('CIVVI_WE_SPEARMEN', 'LOC_CIVVI_WE_SPEARMEN_NAME', 'LOC_CIVVI_WE_SPEARMEN_DESC', 'CivviWarfareSwitch', '1', 'Game', 'CIVVI_WE_SPEARMEN', 'GameOptions', 913),
('CIVVI_WE_CAVALRY', 'LOC_CIVVI_WE_CAVALRY_NAME', 'LOC_CIVVI_WE_CAVALRY_DESC', 'CivviWarfareSwitch', '1', 'Game', 'CIVVI_WE_CAVALRY', 'GameOptions', 914),
('CIVVI_WE_SIEGE', 'LOC_CIVVI_WE_SIEGE_NAME', 'LOC_CIVVI_WE_SIEGE_DESC', 'CivviWarfareSwitch', '1', 'Game', 'CIVVI_WE_SIEGE', 'GameOptions', 915),
('CIVVI_WE_COMMANDER', 'LOC_CIVVI_WE_COMMANDER_NAME', 'LOC_CIVVI_WE_COMMANDER_DESC', 'CivviWarfareSwitch', '1', 'Game', 'CIVVI_WE_COMMANDER', 'GameOptions', 916),
('CIVVI_WE_BARBARIANS', 'LOC_CIVVI_WE_BARBARIANS_NAME', 'LOC_CIVVI_WE_BARBARIANS_DESC', 'CivviWarfareSwitch', '1', 'Game', 'CIVVI_WE_BARBARIANS', 'GameOptions', 917),
-- Off by default: an experiment.
('CIVVI_WE_SIEGEWORKS', 'LOC_CIVVI_WE_SIEGEWORKS_NAME', 'LOC_CIVVI_WE_SIEGEWORKS_DESC', 'CivviWarfareSwitch', '0', 'Game', 'CIVVI_WE_SIEGEWORKS', 'GameOptions', 918),
-- Off by default: the only option that runs a script.
('CIVVI_WE_MEDIC_DAMAGE', 'LOC_CIVVI_WE_MEDIC_DAMAGE_NAME', 'LOC_CIVVI_WE_MEDIC_DAMAGE_DESC', 'CivviWarfareSwitch', '0', 'Game', 'CIVVI_WE_MEDIC_DAMAGE', 'GameOptions', 919);
