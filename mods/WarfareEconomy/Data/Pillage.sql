-- 8. Tile pillaging gives health or gold only. Tiles that feed people or keep animals heal, everything else pays.
-- Healing tiles keep their amount (50). Districts and their buildings keep science, culture, faith and gold.
UPDATE Improvements SET PlunderType='PLUNDER_HEAL',
  PlunderAmount=(SELECT PlunderAmount FROM Improvements WHERE ImprovementType='IMPROVEMENT_FARM')
WHERE ImprovementType IN ('IMPROVEMENT_PASTURE', 'IMPROVEMENT_CAMP', 'IMPROVEMENT_PLANTATION');
UPDATE Improvements SET PlunderType='PLUNDER_GOLD',
  PlunderAmount=(SELECT PlunderAmount FROM Improvements WHERE ImprovementType='IMPROVEMENT_MINE')
WHERE PlunderType IN ('PLUNDER_FAITH', 'PLUNDER_SCIENCE', 'PLUNDER_CULTURE');
