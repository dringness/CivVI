-- 13. Sharp-eyed Scouts: the Scout and its unique versions see 3 tiles, up from 2.
-- Better Balanced Game already gives every later recon unit more sight and leaves only the Scout at 2.
UPDATE Units SET BaseSightRange = 3 WHERE PromotionClass = 'PROMOTION_CLASS_RECON' AND BaseSightRange < 3;
