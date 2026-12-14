-- Week 1.11, Session 1, Task 2: What's Missing
-- Every answer involves rows without a match. Reply lines start with --.

-- ============================================================
-- EMAIL 1 - Dishes nobody orders
-- ============================================================
SELECT m.item_id, m.name, m.restaurant_id
FROM menu_items m
LEFT JOIN order_items oi
  ON oi.item_id = m.item_id
WHERE oi.item_id IS NULL
ORDER BY m.restaurant_id, m.item_id;

-- These menu items have never appeared in a single order.

-- ============================================================
-- EMAIL 2 - Review reminders
-- ============================================================
SELECT o.order_id, o.customer_id
FROM orders o
LEFT JOIN reviews r
  ON r.order_id = o.order_id
WHERE r.review_id IS NULL
ORDER BY o.order_id;

-- These orders have no review yet, so they get the reminder.

-- ============================================================
-- EMAIL 3 - Eat Points invitations
-- ============================================================
SELECT c.name, c.email
FROM customers c
LEFT JOIN loyalty_accounts l
  ON l.customer_id = c.customer_id
WHERE l.account_id IS NULL
ORDER BY c.name;

-- These customers have no loyalty account and should be invited.

-- ============================================================
-- EMAIL 4 (Count it) - Orders per restaurant, including zero
-- ============================================================
SELECT r.name,
       COUNT(o.order_id) AS order_count
FROM restaurants r
LEFT JOIN orders o
  ON o.restaurant_id = r.restaurant_id
GROUP BY r.restaurant_id
ORDER BY order_count DESC, r.name ASC;

-- COUNT(o.order_id) counts matches only, so a restaurant with no orders shows 0.

-- ============================================================
-- EMAIL 5 (Count it) - Menu items per restaurant, smallest first
-- ============================================================
SELECT r.name,
       COUNT(m.item_id) AS item_count
FROM restaurants r
LEFT JOIN menu_items m
  ON m.restaurant_id = r.restaurant_id
GROUP BY r.restaurant_id
ORDER BY item_count ASC, r.name ASC;

-- A restaurant with no menu items would show 0 here.

-- ============================================================
-- EMAIL 6 - Who referred whom
-- ============================================================
SELECT c.name   AS customer_name,
       ref.name AS referred_by_name
FROM customers c
LEFT JOIN customers ref
  ON ref.customer_id = c.referred_by
ORDER BY c.customer_id;

-- A LEFT self-join keeps customers nobody referred; their referrer cell is empty.

-- ============================================================
-- EMAIL 7 (Count it) - Delivered orders per driver, lowest first
-- ============================================================
SELECT d.name,
       COUNT(o.order_id) AS delivered_orders
FROM drivers d
LEFT JOIN orders o
  ON o.driver_id = d.driver_id
 AND o.status = 'delivered'
GROUP BY d.driver_id
ORDER BY delivered_orders ASC, d.name ASC;

-- The status condition sits in the ON clause, not WHERE, so drivers with
-- no delivered orders still appear with 0.

-- ============================================================
-- EMAIL 8 (Count it) - Restaurants with no reviews at all
-- ============================================================
SELECT r.restaurant_id, r.name
FROM restaurants r
LEFT JOIN orders o
  ON o.restaurant_id = r.restaurant_id
LEFT JOIN reviews rv
  ON rv.order_id = o.order_id
GROUP BY r.restaurant_id
HAVING COUNT(rv.review_id) = 0
ORDER BY r.restaurant_id;

-- Chaining two LEFT JOINs keeps restaurants that never had an order either.

-- ============================================================
-- EMAIL 9 (Count it) - Gold customers who never used a reward
-- ============================================================
SELECT c.name
FROM customers c
JOIN loyalty_accounts l
  ON l.customer_id = c.customer_id
WHERE l.tier = 'gold'
  AND NOT EXISTS (
      SELECT 1
      FROM orders o
      JOIN reward_transactions rt
        ON rt.order_id = o.order_id
      WHERE o.customer_id = c.customer_id
  )
ORDER BY c.name;

-- These gold members have never redeemed a single reward.
