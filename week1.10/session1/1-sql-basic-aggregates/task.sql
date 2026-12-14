-- Week 1.10, Session 1, Task 1: SQL basic aggregates
-- COUNT, SUM, AVG, MIN, MAX over the whole table (no grouping yet).

-- 1. How many restaurants are there?
SELECT COUNT(*) AS restaurant_count
FROM restaurants;

-- 2. How many orders are in the database?
SELECT COUNT(*) AS order_count
FROM orders;

-- 3. What is the average price of a menu item, rounded to 2 decimal places?
SELECT ROUND(AVG(price), 2) AS average_price
FROM menu_items;

-- 4. What is the cheapest and the most expensive menu item price?
SELECT MIN(price) AS cheapest,
       MAX(price) AS most_expensive
FROM menu_items;

-- 5. What is the total value of all delivery fees collected?
SELECT ROUND(SUM(delivery_fee), 2) AS total_delivery_fees
FROM orders;

-- 6. COUNT(*) counts rows; COUNT(column) ignores NULLs.
--    Compare the two on orders.driver_id - the difference is the orders
--    that have no driver yet.
SELECT COUNT(*)         AS all_orders,
       COUNT(driver_id) AS orders_with_driver
FROM orders;

-- 7. What is the average star rating across all reviews, to 2 decimal places?
SELECT ROUND(AVG(rating), 2) AS average_rating
FROM reviews;

-- 8. How many menu items are vegetarian?
SELECT COUNT(*) AS vegetarian_items
FROM menu_items
WHERE is_vegetarian = 1;

-- 9. How many order lines (individual items sold) are there in total,
--    and what is the average quantity per line?
SELECT COUNT(*)                  AS order_lines,
       ROUND(AVG(quantity), 2)   AS average_quantity
FROM order_items;
