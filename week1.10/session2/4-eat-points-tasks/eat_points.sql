-- eat points review

-- 1. rewards for 300 points or less, cheapest first
select name, points_cost, tier_required
from rewards
where points_cost <= 300
order by points_cost;

-- 2. accounts created in november 2026
select count(*) from loyalty_accounts
where date_created like '2026-11%';
-- 10 accounts

-- 3. add the garlic bread reward
insert into rewards (name, points_cost, tier_required)
values ('Free garlic bread', 150, 'bronze');

select * from rewards order by points_cost;

-- 4. move account 5 up to silver
select account_id, tier from loyalty_accounts where account_id = 5;

update loyalty_accounts
set tier = 'silver'
where account_id = 5;

select account_id, tier from loyalty_accounts where account_id = 5;

-- 5. try platinum on account 6
-- update loyalty_accounts set tier = 'platinum' where account_id = 6;
-- it fails with: CHECK constraint failed: tier IN ('bronze','silver','gold')
-- the tier column has a check constraint so only the three real tiers are allowed

-- 6. total points spent and average per transaction
select sum(points_cost), round(avg(points_cost), 1)
from reward_transactions;
-- 26950 points total, 280.7 average

-- 7. tiers with more than 10 accounts
select tier, count(*)
from loyalty_accounts
group by tier
having count(*) > 10;
-- bronze 47 and silver 21, gold only has 4

-- 8. names of gold customers
select c.name
from customers c
join loyalty_accounts l on l.customer_id = c.customer_id
where l.tier = 'gold';

-- 9. reward usage - name, times used, points spent
select r.name, count(rt.order_id) as uses, coalesce(sum(rt.points_cost), 0) as spent
from rewards r
left join reward_transactions rt on rt.reward_id = r.reward_id
group by r.reward_id
order by uses desc;

-- 10. every reward transaction with reward name and order time
select rt.order_id, r.name, o.order_time
from reward_transactions rt
join rewards r on r.reward_id = rt.reward_id
join orders o on o.order_id = rt.order_id
order by o.order_time;

-- 11. customers who spent over 500 points
select c.name, sum(rt.points_cost) as total
from reward_transactions rt
join orders o on o.order_id = rt.order_id
join loyalty_accounts l on l.customer_id = o.customer_id
join customers c on c.customer_id = l.customer_id
group by c.customer_id
having sum(rt.points_cost) > 500
order by total desc;

-- 12. transactions that broke the tier rule
select rt.order_id, r.name, r.tier_required, l.tier
from reward_transactions rt
join rewards r on r.reward_id = rt.reward_id
join orders o on o.order_id = rt.order_id
join loyalty_accounts l on l.customer_id = o.customer_id
where (r.tier_required = 'silver' and l.tier = 'bronze')
   or (r.tier_required = 'gold' and l.tier in ('bronze', 'silver'));
-- no rows, so nobody broke it

-- 13.1 points earned (50 for each order from the account creation date)
select l.account_id, count(o.order_id) * 50 as earned
from loyalty_accounts l
left join orders o on o.customer_id = l.customer_id
  and o.order_time >= l.date_created
group by l.account_id;

-- 13.2 points spent
select l.account_id, coalesce(sum(rt.points_cost), 0) as spent
from loyalty_accounts l
left join orders o on o.customer_id = l.customer_id
left join reward_transactions rt on rt.order_id = o.order_id
group by l.account_id;

-- 13.3 earned vs spent
select e.account_id, e.earned, coalesce(s.spent, 0) as spent, e.earned - coalesce(s.spent, 0) as balance
from (
    select l.account_id, count(o.order_id) * 50 as earned
    from loyalty_accounts l
    left join orders o on o.customer_id = l.customer_id
      and o.order_time >= l.date_created
    group by l.account_id
) e
left join (
    select l.account_id, sum(rt.points_cost) as spent
    from loyalty_accounts l
    join orders o on o.customer_id = l.customer_id
    join reward_transactions rt on rt.order_id = o.order_id
    group by l.account_id
) s on s.account_id = e.account_id
order by balance
limit 10;
-- some accounts are negative which means they spent more than they earned by this rule.
-- the database should probably store a balance and refuse a redemption if the balance is too low.

-- 14.1 add a tier_history entity, 1 to many from loyalty_account: one account has many history rows.
-- 14.2
create table if not exists tier_history (
    history_id integer primary key,
    account_id integer not null,
    tier text not null check (tier in ('bronze', 'silver', 'gold')),
    changed_on text not null,
    foreign key (account_id) references loyalty_accounts(account_id)
);
