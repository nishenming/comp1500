-- 1
select name, points_cost, tier_required
from rewards
where points_cost <= 300
order by points_cost;

-- 2
select count(*) from loyalty_accounts
where date_created like '2026-11%';

-- 3
insert into rewards (name, points_cost, tier_required)
values ('Free garlic bread', 150, 'bronze');

-- 4
select account_id, tier from loyalty_accounts where account_id = 5;

update loyalty_accounts
set tier = 'silver'
where account_id = 5;

select account_id, tier from loyalty_accounts where account_id = 5;

-- 5
-- update loyalty_accounts set tier = 'platinum' where account_id = 6;
-- fails: CHECK constraint failed: tier IN ('bronze','silver','gold')
-- the check constraint on the tier column only allows the three real tiers

-- 6
select sum(points_cost), round(avg(points_cost), 1)
from reward_transactions;

-- 7
select tier, count(*)
from loyalty_accounts
group by tier
having count(*) > 10;

-- 8
select c.name
from customers c
join loyalty_accounts l on l.customer_id = c.customer_id
where l.tier = 'gold';

-- 9
select r.name, count(rt.order_id) as uses, coalesce(sum(rt.points_cost), 0) as spent
from rewards r
left join reward_transactions rt on rt.reward_id = r.reward_id
group by r.reward_id
order by uses desc;

-- 10
select rt.order_id, r.name, o.order_time
from reward_transactions rt
join rewards r on r.reward_id = rt.reward_id
join orders o on o.order_id = rt.order_id
order by o.order_time;

-- 11
select c.name, sum(rt.points_cost) as total
from reward_transactions rt
join orders o on o.order_id = rt.order_id
join loyalty_accounts l on l.customer_id = o.customer_id
join customers c on c.customer_id = l.customer_id
group by c.customer_id
having sum(rt.points_cost) > 500
order by total desc;

-- 12
select rt.order_id, r.name, r.tier_required, l.tier
from reward_transactions rt
join rewards r on r.reward_id = rt.reward_id
join orders o on o.order_id = rt.order_id
join loyalty_accounts l on l.customer_id = o.customer_id
where (r.tier_required = 'silver' and l.tier = 'bronze')
   or (r.tier_required = 'gold' and l.tier in ('bronze', 'silver'));

-- 13.1
select l.account_id, count(o.order_id) * 50 as earned
from loyalty_accounts l
left join orders o on o.customer_id = l.customer_id
  and o.order_time >= l.date_created
group by l.account_id;

-- 13.2
select l.account_id, coalesce(sum(rt.points_cost), 0) as spent
from loyalty_accounts l
left join orders o on o.customer_id = l.customer_id
left join reward_transactions rt on rt.order_id = o.order_id
group by l.account_id;

-- 13.3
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
order by balance;
-- some accounts come out negative, so they spent more than the 50 per order rule gives them.
-- either the rule is incomplete or points were given another way. a real system should
-- store a balance and block a redemption that would take it below zero.

-- 14.1
-- add a tier_history entity joined to loyalty_account, one to many: one account has many history rows.
-- loyalty_account keeps its current tier, the new table only records when it changed.
-- 14.2
create table if not exists tier_history (
    history_id integer primary key,
    account_id integer not null,
    tier text not null check (tier in ('bronze', 'silver', 'gold')),
    changed_on text not null,
    foreign key (account_id) references loyalty_accounts(account_id)
);
