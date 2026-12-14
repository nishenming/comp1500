-- group by practice

-- restaurants per cuisine
select cuisine, count(*)
from restaurants
group by cuisine
order by 2 desc;

-- menu items per restaurant
select restaurant_id, count(*)
from menu_items
group by restaurant_id
order by 2 desc;

-- average price per restaurant
select restaurant_id, round(avg(price), 2)
from menu_items
group by restaurant_id
order by 2 desc;

-- veg items per restaurant
select restaurant_id, count(*)
from menu_items
where is_vegetarian = 1
group by restaurant_id;

-- orders per status
select status, count(*)
from orders
group by status
order by 2 desc;

-- average fee per status
select status, round(avg(delivery_fee), 2)
from orders
group by status;

-- reviews per rating
select rating, count(*)
from reviews
group by rating
order by rating desc;

-- restaurants with under 20 orders (having filters groups)
select restaurant_id, count(*)
from orders
group by restaurant_id
having count(*) < 20;

-- veg restaurants: 3+ veg items and avg veg price over 8
select restaurant_id, round(avg(price), 2), count(*)
from menu_items
where is_vegetarian = 1
group by restaurant_id
having count(*) >= 3 and avg(price) > 8
order by 2 desc
limit 5;
