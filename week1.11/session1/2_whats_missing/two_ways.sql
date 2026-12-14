-- Week 1.11, Session 1: two of the emails, solved a second way.
-- Each pair must return exactly the same rows as the version in missing.sql.

-- ============================================================
-- Email 1 (a) - LEFT JOIN + IS NULL  (the version in missing.sql)
-- ============================================================
SELECT m.item_id, m.name, m.restaurant_id
FROM menu_items m
LEFT JOIN order_items oi
  ON oi.item_id = m.item_id
WHERE oi.item_id IS NULL
ORDER BY m.restaurant_id, m.item_id;

-- ============================================================
-- Email 1 (b) - NOT IN with a subquery
-- ============================================================
SELECT m.item_id, m.name, m.restaurant_id
FROM menu_items m
WHERE m.item_id NOT IN (
    SELECT item_id
    FROM order_items
    WHERE item_id IS NOT NULL
)
ORDER BY m.restaurant_id, m.item_id;

-- ============================================================
-- Email 3 (a) - LEFT JOIN + IS NULL
-- ============================================================
SELECT c.name, c.email
FROM customers c
LEFT JOIN loyalty_accounts l
  ON l.customer_id = c.customer_id
WHERE l.account_id IS NULL
ORDER BY c.name;

-- ============================================================
-- Email 3 (b) - NOT EXISTS
-- ============================================================
SELECT c.name, c.email
FROM customers c
WHERE NOT EXISTS (
    SELECT 1
    FROM loyalty_accounts l
    WHERE l.customer_id = c.customer_id
)
ORDER BY c.name;

-- All four queries above return identical rows pairwise; the anti-join
-- (LEFT JOIN ... IS NULL) and the anti-subquery (NOT IN / NOT EXISTS)
-- are two spellings of the same question.
