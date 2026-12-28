-- Part of Caravans Haul Ore. Every improved strategic resource gives 2 a turn for every player, so taking
-- away 2 leaves exactly 0. Without this, Coal, Oil, Aluminum and Uranium would still leak 1 a turn.
-- Gathering Storm only: other rules have no such table. Kept apart so an error here stops nothing else.
UPDATE Resource_Consumption SET ImprovedExtractionRate = 2 WHERE ImprovedExtractionRate > 2;
