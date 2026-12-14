-- Week 1.10, Session 2, Task 4: Eat Points - the launch review
-- Answers are in the comments under each query.

-- ============================================================
-- 1. Rewards costing 300 points or fewer, cheapest first
-- ============================================================
SELECT name, points_cost, tier_required
FROM rewards
WHERE points_cost <= 300
ORDER BY points_cost ASC;

-- Four rewards qualify: Free delivery (200), GBP2 off (250), Free drink (300).

-- ============================================================
-- 2. Loyalty accounts created in November 2026
-- ============================================================
SELECT COUNT(*) AS accounts_created_nov_2026
FROM loyalty_accounts
WHERE date_created LIKE '2026-11%';

-- 10 accounts were created in November 2026.

-- ============================================================
-- 3. Add the new reward: Free garlic bread, 150 points, bronze and above
-- ============================================================
INSERT INTO rewards (name, points_cost, tier_required)
VALUES ('Free garlic bread', 150, 'bronze');

SELECT * FROM rewards ORDER BY points_cost ASC;

-- Added. At 150 points it is now the cheapest reward on the list.

-- ============================================================
-- 4. Move loyalty account 5 up to silver (check before and after)
-- ============================================================
SELECT account_id, customer_id, tier FROM loyalty_accounts WHERE account_id = 5;

UPDATE loyalty_accounts
SET tier = 'silver'
WHERE account_id = 5;

SELECT account_id, customer_id, tier FROM loyalty_accounts WHERE account_id = 5;

-- Account 5 went from bronze to silver; the before/after SELECTs confirm it.

-- ============================================================
-- 5. Try to set account 6 to 'platinum'. What happens?
-- ============================================================
-- UPDATE loyalty_accounts SET tier = 'platinum' WHERE account_id = 6;
--
-- This fails with: CHECK constraint failed: tier IN ('bronze','silver','gold')
--
-- The tier column carries a CHECK constraint limiting it to the three real
-- tiers, so the table can never hold an invalid tier.

-- ============================================================
-- 6. Total points spent, and average points per transaction (1 dp)
-- ============================================================
SELECT SUM(points_cost)             AS total_points_spent,
       ROUND(AVG(points_cost), 1)   AS average_points_per_transaction
FROM reward_transactions;

-- 26,950 points spent across 96 transactions, averaging 280.7 each.

-- ============================================================
-- 7. Tiers with more than 10 accounts
-- ============================================================
SELECT tier, COUNT(*) AS account_count
FROM loyalty_accounts
GROUP BY tier
HAVING COUNT(*) > 10
ORDER BY account_count DESC;

-- Bronze (47) and silver (21) pass the threshold; gold (4) does not.

-- ============================================================
-- 8. Names of all customers with a gold account
-- ============================================================
SELECT c.name
FROM customers c
JOIN loyalty_accounts l
  ON l.customer_id = c.customer_id
WHERE l.tier = 'gold'
ORDER BY c.name;

-- Four customers hold a gold account.

-- ============================================================
-- 9. Each reward: name, times used, total points spent. Most popular first.
-- ============================================================
SELECT r.name,
       COUNT(rt.order_id)               AS times_used,
       COALESCE(SUM(rt.points_cost), 0) AS total_points_spent
FROM rewards r
LEFT JOIN reward_transactions rt
  ON rt.reward_id = r.reward_id
GROUP BY r.reward_id
ORDER BY times_used DESC, r.name ASC;

-- GBP2 off and Free drink are tied on 27 uses; Chef's special tasting box is unused.

-- ============================================================
-- 10. Every reward transaction with the reward name and the order time
-- ============================================================
SELECT rt.order_id,
       r.name       AS reward_name,
       o.order_time
FROM reward_transactions rt
JOIN rewards r
  ON rt.reward_id = r.reward_id
JOIN orders o
  ON rt.order_id = o.order_id
ORDER BY o.order_time;

-- 96 rows; joining orders is what brings in the time.

-- ============================================================
-- STRETCH
-- ============================================================

-- ============================================================
-- 11. Customers who have spent more than 500 points, highest first
-- ============================================================
SELECT c.name,
       SUM(rt.points_cost) AS total_points_spent
FROM reward_transactions rt
JOIN orders o
  ON o.order_id = rt.order_id
JOIN loyalty_accounts l
  ON l.customer_id = o.customer_id
JOIN customers c
  ON c.customer_id = l.customer_id
GROUP BY c.customer_id
HAVING SUM(rt.points_cost) > 500
ORDER BY total_points_spent DESC;

-- Only a handful of customers pass 500 points.

-- ============================================================
-- 12. Reward transactions that break the tier rule
-- ============================================================
SELECT rt.order_id,
       r.name            AS reward_name,
       r.tier_required,
       l.tier            AS account_tier
FROM reward_transactions rt
JOIN rewards r
  ON r.reward_id = rt.reward_id
JOIN orders o
  ON o.order_id = rt.order_id
JOIN loyalty_accounts l
  ON l.customer_id = o.customer_id
WHERE (r.tier_required = 'silver' AND l.tier = 'bronze')
   OR (r.tier_required = 'gold'   AND l.tier IN ('bronze', 'silver'));

-- Any rows here are redemptions made by an account below the required tier.

-- ============================================================
-- 13. Points earned vs points spent
-- ============================================================

-- 13.1 Points earned: orders placed on or after the account was created earn 50 each
SELECT l.account_id,
       COUNT(o.order_id) * 50 AS points_earned
FROM loyalty_accounts l
LEFT JOIN orders o
  ON o.customer_id = l.customer_id
 AND o.order_time >= l.date_created
GROUP BY l.account_id
ORDER BY points_earned DESC;

-- 13.2 Points spent per account
SELECT l.account_id,
       COALESCE(SUM(rt.points_cost), 0) AS points_spent
FROM loyalty_accounts l
LEFT JOIN orders o
  ON o.customer_id = l.customer_id
LEFT JOIN reward_transactions rt
  ON rt.order_id = o.order_id
GROUP BY l.account_id
ORDER BY points_spent DESC;

-- 13.3 Compare the two side by side
SELECT e.account_id,
       e.points_earned,
       COALESCE(s.points_spent, 0)                   AS points_spent,
       e.points_earned - COALESCE(s.points_spent, 0) AS balance
FROM (
    SELECT l.account_id, COUNT(o.order_id) * 50 AS points_earned
    FROM loyalty_accounts l
    LEFT JOIN orders o
      ON o.customer_id = l.customer_id
     AND o.order_time >= l.date_created
    GROUP BY l.account_id
) e
LEFT JOIN (
    SELECT l.account_id, SUM(rt.points_cost) AS points_spent
    FROM loyalty_accounts l
    JOIN orders o
      ON o.customer_id = l.customer_id
    JOIN reward_transactions rt
      ON rt.order_id = o.order_id
    GROUP BY l.account_id
) s
  ON s.account_id = e.account_id
ORDER BY balance ASC
LIMIT 10;

-- Some accounts end up with a negative balance: they spent more points than
-- the 50-per-order rule says they earned. Either the earning rule is
-- incomplete or points were granted another way. A real system would store a
-- balance and refuse a redemption when it is too low (a CHECK or a trigger).

-- ============================================================
-- 14. Tier history
-- ============================================================

-- 14.1 ERD change:
--   Add a new entity TIER_HISTORY joined to LOYALTY_ACCOUNT as 1-to-many
--   (one account, many history rows). Each row records the tier reached and
--   the date it changed. LOYALTY_ACCOUNT keeps 'tier' as the current value,
--   so the new table only adds history and breaks no existing queries.

-- 14.2 CREATE TABLE for the new entity
CREATE TABLE IF NOT EXISTS tier_history (
    history_id  INTEGER PRIMARY KEY,
    account_id  INTEGER NOT NULL,
    tier        TEXT    NOT NULL
                CHECK (tier IN ('bronze', 'silver', 'gold')),
    changed_on  TEXT    NOT NULL,
    FOREIGN KEY (account_id) REFERENCES loyalty_accounts(account_id)
);
