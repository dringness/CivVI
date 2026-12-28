-- Sharper AI: build nuclear weapons. Loaded by both Nuclear Weapons settings.
-- When the AI may launch is set in NukesDeterrent.sql or NukesRetaliation.sql.

-- 1. Nuclear weapons are worth 20% more, the dose of the game's own Nuke Lover agenda.
INSERT INTO AiListTypes (ListType) VALUES ('CIV2P_NukeValue');
INSERT INTO AiLists (ListType, LeaderType, System)
VALUES ('CIV2P_NukeValue', 'TRAIT_LEADER_MAJOR_CIV', 'PseudoYields');
INSERT INTO AiFavoredItems (ListType, Item, Favored, Value)
VALUES ('CIV2P_NukeValue', 'PSEUDOYIELD_NUCLEAR_WEAPON', 1, 20);

-- 2. Favor the projects that build them, the way the game favors space projects.
INSERT INTO AiListTypes (ListType) VALUES ('CIV2P_NukeProjects');
INSERT INTO AiLists (ListType, LeaderType, System)
VALUES ('CIV2P_NukeProjects', 'TRAIT_LEADER_MAJOR_CIV', 'Projects');
INSERT INTO AiFavoredItems (ListType, Item, Favored, Value) VALUES
('CIV2P_NukeProjects', 'PROJECT_MANHATTAN_PROJECT', 1, 0),
('CIV2P_NukeProjects', 'PROJECT_BUILD_NUCLEAR_DEVICE', 1, 0),
('CIV2P_NukeProjects', 'PROJECT_OPERATION_IVY', 1, 0),
('CIV2P_NukeProjects', 'PROJECT_BUILD_THERMONUCLEAR_DEVICE', 1, 0);

-- 3. From the Modern Era, go for the technology.
INSERT INTO AiListTypes (ListType) VALUES ('CIV2P_NukeTechs');
INSERT INTO AiLists (ListType, System) VALUES ('CIV2P_NukeTechs', 'Technologies');
INSERT INTO AiFavoredItems (ListType, Item, Favored, Value)
VALUES ('CIV2P_NukeTechs', 'TECH_NUCLEAR_FISSION', 1, 0);
INSERT INTO Strategy_Priorities (StrategyType, ListType)
SELECT StrategyType, 'CIV2P_NukeTechs' FROM Strategies
WHERE StrategyType = 'STRATEGY_MODERN_CHANGES';
