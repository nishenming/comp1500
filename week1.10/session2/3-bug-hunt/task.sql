-- Bug hunt: fix each query so it runs and answers its question.

-- 1 (fixed: qualify restaurant_id, it exists in both tables)
SELECT o.restaurant_id, r.name
FROM orders o
JOIN restaurants r
  ON o.restaurant_id = r.restaurant_id;

-- 2 (fixed: join on the driver, not the customer)
SELECT o.order_id, d.name
FROM orders o
JOIN drivers d
  ON o.driver_id = d.driver_id;

-- 3 (fixed: added the missing ON condition)
SELECT o.order_id, c.name
FROM orders o
JOIN customers c
  ON o.customer_id = c.customer_id;

-- 4 (fixed: orders link to menu items through order_items)
SELECT o.order_id, m.name
FROM orders o
JOIN order_items oi
  ON oi.order_id = o.order_id
JOIN menu_items m
  ON m.item_id = oi.item_id;

-- 5 (fixed: added GROUP BY so COUNT is per restaurant)
SELECT r.name, COUNT(*) AS order_count
FROM orders o
JOIN restaurants r
  ON o.restaurant_id = r.restaurant_id
GROUP BY r.restaurant_id
ORDER BY order_count DESC;
