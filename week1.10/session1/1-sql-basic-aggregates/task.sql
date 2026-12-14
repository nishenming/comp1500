-- basic aggregates, whole table at a time

-- how many restaurants
select count(*) from restaurants;

-- how many orders
select count(*) from orders;

-- average menu price
select round(avg(price), 2) from menu_items;

-- cheapest and dearest
select min(price), max(price) from menu_items;

-- total delivery fees
select round(sum(delivery_fee), 2) from orders;

-- count(*) vs count(column) - count(column) skips nulls
select count(*), count(driver_id) from orders;

-- average star rating
select round(avg(rating), 2) from reviews;

-- veg items only
select count(*) from menu_items where is_vegetarian = 1;

-- order lines + average quantity
select count(*), round(avg(quantity), 2) from order_items;
