-- simple joins

-- loyalty accounts per tier
select tier, count(*) from loyalty_accounts group by tier;

-- order id + restaurant name
select o.order_id, r.name
from orders o
join restaurants r on r.restaurant_id = o.restaurant_id;

-- menu item + its restaurant
select m.name, r.name
from menu_items m
join restaurants r on r.restaurant_id = m.restaurant_id;

-- loyalty tier + customer name
select l.tier, c.name
from loyalty_accounts l
join customers c on c.customer_id = l.customer_id;

-- italian orders, newest first
select o.order_id, o.order_time
from orders o
join restaurants r on r.restaurant_id = o.restaurant_id
where r.cuisine = 'Italian'
order by o.order_time desc;

-- reward transactions with reward name
select rt.order_id, r.name, rt.points_cost
from reward_transactions rt
join rewards r on r.reward_id = rt.reward_id;

-- menu items per restaurant, by name
select r.name, count(m.item_id)
from restaurants r
left join menu_items m on m.restaurant_id = r.restaurant_id
group by r.restaurant_id
order by 2 desc;

-- delivered orders per driver
select d.name, count(o.order_id) as delivered
from drivers d
left join orders o on o.driver_id = d.driver_id and o.status = 'delivered'
group by d.driver_id
order by delivered desc;

-- most popular reward
select r.name, count(*) as uses
from reward_transactions rt
join rewards r on r.reward_id = rt.reward_id
group by r.reward_id
order by uses desc
limit 1;

-- challenge: average rating per restaurant
select r.name, round(avg(rv.rating), 1) as avg_rating
from restaurants r
left join orders o on o.restaurant_id = r.restaurant_id
left join reviews rv on rv.order_id = o.order_id
group by r.restaurant_id
order by avg_rating desc;
