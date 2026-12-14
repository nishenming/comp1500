-- Week 1.10, Session 1, Task 2: SQL GROUP BY
-- One row per group, with an aggregate computed inside each group.

-- 1. How many restaurants are there for each cuisine?
SELECT cuisine, COUNT(*) AS restaurant_count
FROM restaurants
GROUP BY cuisine
ORDER BY restaurant_count DESC, cuisine ASC;

-- 2. How many menu items does each restaurant have?
SELECT restaurant_id, COUNT(*) AS item_count
FROM menu_items
GROUP BY restaurant_id
ORDER BY item_count DESC;

-- 3. What is the average price of a menu item per restaurant,
--    rounded to 2 decimal places, most expensive first?
SELECT restaurant_id,
       ROUND(AVG(price), 2) AS average_price
FROM menu_items
GROUP BY restaurant_id
ORDER BY average_price DESC;

-- 4. How many vegetarian items does each restaurant offer?
SELECT restaurant_id, COUNT(*) AS vegetarian_items
FROM menu_items
WHERE is_vegetarian = 1
GROUP BY restaurant_id;

-- 5. How many orders are there per status?
SELECT status, COUNT(*) AS order_count
FROM orders
GROUP BY status
ORDER BY order_count DESC;

-- 6. What is the average delivery fee per status, to 2 decimal places?
SELECT status,
       ROUND(AVG(delivery_fee), 2) AS average_delivery_fee
FROM orders
GROUP BY status;

-- 7. How many reviews are there for each star rating?
SELECT rating, COUNT(*) AS review_count
FROM reviews
GROUP BY rating
ORDER BY rating DESC;

-- 8. HAVING filters groups, WHERE filters rows.
--    Which restaurants have fewer than 20 orders?
SELECT restaurant_id, COUNT(*) AS order_count
FROM orders
GROUP BY restaurant_id
HAVING COUNT(*) < 20
ORDER BY order_count ASC;

-- 9. Which restaurants have at least 3 vegetarian items and an average
--    vegetarian price above 8.00? Show the 5 most expensive averages.
SELECT restaurant_id,
       ROUND(AVG(price), 2) AS average_price,
       COUNT(*)             AS vegetarian_items
FROM menu_items
WHERE is_vegetarian = 1
GROUP BY restaurant_id
HAVING COUNT(*) >= 3
   AND AVG(price) > 8.00
ORDER BY average_price DESC
LIMIT 5;
