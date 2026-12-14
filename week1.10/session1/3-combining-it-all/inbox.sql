-- inbox task

-- email 1 - average delivery fee
select round(avg(delivery_fee), 2) from orders;
-- average delivery fee is 2.37

-- email 2 - customers with no phone
select count(*) from customers where phone is null;
-- 56 customers have no phone number

-- email 3 - restaurants per cuisine
select cuisine, count(*)
from restaurants
group by cuisine
order by 2 desc;
-- italian and indian have the most, 4 each

-- email 4 - orders with no driver
select count(*) from orders where driver_id is null;
-- 51 orders still need a driver

-- email 5 - busiest restaurant
select restaurant_id, count(*) as orders
from orders
group by restaurant_id
order by orders desc
limit 1;
-- restaurant 1 has the most orders, 200

-- email 6 - most orders by one driver
select driver_id, count(*) as delivered
from orders
where status = 'delivered'
group by driver_id
order by delivered desc
limit 1;
-- the busiest driver delivered 87 orders

-- email 7 - most common rating
select rating, count(*)
from reviews
group by rating
order by 2 desc
limit 1;
-- 5 stars, given 158 times

-- email 8 - cuisines with more than 3 restaurants
select cuisine, count(*)
from restaurants
group by cuisine
having count(*) > 3;
-- only italian and indian, 4 each

-- email 9 - any empty menus?
select r.restaurant_id, r.name
from restaurants r
left join menu_items m on m.restaurant_id = r.restaurant_id
where m.item_id is null;
-- none, every restaurant has items

-- and the smallest menu
select r.name, count(m.item_id) as items
from restaurants r
left join menu_items m on m.restaurant_id = r.restaurant_id
group by r.restaurant_id
order by items
limit 3;
-- smallest menus have 8 items

-- email 10 - referrals
select referred_by, count(*)
from customers
where referred_by is not null
group by referred_by
having count(*) > 1;
-- nobody referred more than one person

-- who referred the most then
select referred_by, count(*) as refs
from customers
where referred_by is not null
group by referred_by
order by refs desc
limit 1;
-- customers 6 and 67 both referred 2
