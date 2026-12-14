-- How many loyalty account holders are there in each tier? Show the tier and the count.
SELECT tier, COUNT(*) AS accounts
FROM loyalty_accounts
GROUP BY tier;

-- Show each order's ID next to the name of the restaurant it came from.
SELECT o.order_id, r.name AS restaurant_name
FROM orders o
JOIN restaurants r
  ON o.restaurant_id = r.restaurant_id;

-- Show each menu item's name next to its restaurant's name.
SELECT m.name AS item_name, r.name AS restaurant_name
FROM menu_items m
JOIN restaurants r
  ON m.restaurant_id = r.restaurant_id;

-- Show each loyalty account's tier next to the customer's name.
SELECT l.tier, c.name AS customer_name
FROM loyalty_accounts l
JOIN customers c
  ON l.customer_id = c.customer_id;

-- List all orders from Italian restaurants, newest first.
SELECT o.order_id, o.order_time, r.name AS restaurant_name
FROM orders o
JOIN restaurants r
  ON o.restaurant_id = r.restaurant_id
WHERE r.cuisine = 'Italian'
ORDER BY o.order_time DESC;

-- Show every reward transaction with the reward's name instead of its ID.
SELECT rt.order_id, r.name AS reward_name, rt.points_cost
FROM reward_transactions rt
JOIN rewards r
  ON rt.reward_id = r.reward_id;

-- How many menu items does each restaurant offer? Show the restaurant's name.
SELECT r.name AS restaurant_name, COUNT(m.item_id) AS item_count
FROM restaurants r
LEFT JOIN menu_items m
  ON m.restaurant_id = r.restaurant_id
GROUP BY r.restaurant_id
ORDER BY item_count DESC;

-- How many orders has each driver delivered? Show the driver's name, busiest first.
SELECT d.name AS driver_name, COUNT(o.order_id) AS delivered_count
FROM drivers d
LEFT JOIN orders o
  ON o.driver_id = d.driver_id
 AND o.status = 'delivered'
GROUP BY d.driver_id
ORDER BY delivered_count DESC;

-- Which reward has been used the most? Show its name.
SELECT r.name AS reward_name, COUNT(*) AS times_used
FROM reward_transactions rt
JOIN rewards r
  ON rt.reward_id = r.reward_id
GROUP BY r.reward_id
ORDER BY times_used DESC
LIMIT 1;

-- Challenge: What is the average rating of reviews for each restaurant? Show the restaurant's name, rounded to 1 decimal place.
SELECT r.name AS restaurant_name, ROUND(AVG(rv.rating), 1) AS avg_rating
FROM restaurants r
LEFT JOIN orders o
  ON o.restaurant_id = r.restaurant_id
LEFT JOIN reviews rv
  ON rv.order_id = o.order_id
GROUP BY r.restaurant_id
ORDER BY avg_rating DESC;
