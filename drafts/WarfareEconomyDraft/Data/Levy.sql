-- City-state armies for hire: the suzerain (3 envoys or more, and the most of anyone) pays about half. The price is a
-- share of what buying the units would cost: 12% instead of 25%. Discounts that a leader or a policy gives still apply.
UPDATE GlobalParameters SET Value = CAST(Value AS INTEGER) / 2 WHERE Name = 'LEVY_MILITARY_PERCENT_OF_UNIT_PURCHASE_COST';
