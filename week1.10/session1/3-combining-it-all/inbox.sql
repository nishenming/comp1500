-- Week 1.10, Session 1, Task 3: Inbox
-- Each query answers one email; the comment below it is the one-line reply.

-- ============================================================
-- EMAIL 1 - Average delivery fee (2 decimal places)
-- ============================================================
SELECT ROUND(AVG(delivery_fee), 2) AS average_delivery_fee
FROM orders;

-- The average delivery fee across all orders is £2.37.

-- ============================================================
-- EMAIL 2 - Customers with no phone number
-- ============================================================
SELECT COUNT(*) AS customers_without_phone
FROM customers
WHERE phone IS NULL;

-- 56 customers have no phone number on file.

-- ============================================================
-- EMAIL 3 - Restaurants per cuisine
-- ============================================================
SELECT cuisine, COUNT(*) AS restaurant_count
FROM restaurants
GROUP BY cuisine
ORDER BY restaurant_count DESC, cuisine ASC;

-- The most common cuisines are Italian and Indian with 4 restaurants each;
-- the other eleven cuisines all have 2.

-- ============================================================
-- EMAIL 4 - Orders with no driver yet
-- ============================================================
SELECT COUNT(*) AS orders_without_driver
FROM orders
WHERE driver_id IS NULL;

-- 51 orders don't have a driver yet.

-- ============================================================
-- EMAIL 5 - Busiest restaurant
-- ============================================================
SELECT restaurant_id, COUNT(*) AS order_count
FROM orders
GROUP BY restaurant_id
ORDER BY order_count DESC
LIMIT 1;

-- Restaurant 1 (Bella Napoli) has taken the most orders, 200 in total.

-- ============================================================
-- EMAIL 6 - Most orders delivered by one driver
-- ============================================================
SELECT driver_id, COUNT(*) AS order_count
FROM orders
WHERE driver_id IS NOT NULL
  AND status = 'delivered'
GROUP BY driver_id
ORDER BY order_count DESC
LIMIT 1;

-- The busiest driver has delivered 87 orders - worth checking that's not too many.

-- ============================================================
-- EMAIL 7 - Most common star rating
-- ============================================================
SELECT rating, COUNT(*) AS times_given
FROM reviews
GROUP BY rating
ORDER BY times_given DESC
LIMIT 1;

-- 5 stars is the most common rating, given 158 times.

-- ============================================================
-- EMAIL 8 - Cuisines with more than 3 restaurants
-- ============================================================
SELECT cuisine, COUNT(*) AS restaurant_count
FROM restaurants
GROUP BY cuisine
HAVING COUNT(*) > 3
ORDER BY restaurant_count DESC;

-- Only Italian and Indian have more than 3 restaurants (4 each).

-- ============================================================
-- EMAIL 9 - Empty menus? And the smallest ones
-- ============================================================
SELECT COUNT(*) AS restaurants_without_items
FROM restaurants r
LEFT JOIN menu_items m
  ON m.restaurant_id = r.restaurant_id
WHERE m.item_id IS NULL;

SELECT r.name, COUNT(m.item_id) AS item_count
FROM restaurants r
LEFT JOIN menu_items m
  ON m.restaurant_id = r.restaurant_id
GROUP BY r.restaurant_id
ORDER BY item_count ASC, r.name ASC
LIMIT 3;

-- Yes, every restaurant has at least one item; the smallest menus hold 8 items
-- (Brooklyn Burger Co, Seoul Kitchen, Sakura House and Island Pot are tied).

-- ============================================================
-- EMAIL 10 - Referrals
-- ============================================================
SELECT referred_by, COUNT(*) AS referred_count
FROM customers
WHERE referred_by IS NOT NULL
GROUP BY referred_by
HAVING COUNT(*) > 1;

SELECT referred_by, COUNT(*) AS referred_count
FROM customers
WHERE referred_by IS NOT NULL
GROUP BY referred_by
ORDER BY referred_count DESC, referred_by ASC
LIMIT 1;

-- Nobody was referred more than once; customers 6 and 67 are tied with 2 referrals each.
