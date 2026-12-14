select m.last_name, round(sum(cost), 2) as total
from members m
join trips t on t.member_id = m.member_id
join bikes b on b.bike_id = t.bike_id
where b.bike_type = 'electric'
group by m.member_id
having sum(cost) > 50
order by total desc;
