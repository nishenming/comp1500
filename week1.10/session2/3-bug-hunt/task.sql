-- bug hunt - fixed each one

-- 1. restaurant_id exists in both tables so it needs the o.
select o.restaurant_id, r.name
from orders o
join restaurants r on r.restaurant_id = o.restaurant_id;

-- 2. joined on customer_id instead of driver_id
select o.order_id, d.name
from orders o
join drivers d on d.driver_id = o.driver_id;

-- 3. the join had no ON at all
select o.order_id, c.name
from orders o
join customers c on c.customer_id = o.customer_id;

-- 4. orders and menu_items aren't linked directly, order_items sits between them
select o.order_id, m.name
from orders o
join order_items oi on oi.order_id = o.order_id
join menu_items m on m.item_id = oi.item_id;

-- 5. no group by, so count was counting everything
select r.name, count(*) as orders
from orders o
join restaurants r on r.restaurant_id = o.restaurant_id
group by r.restaurant_id
order by orders desc;
