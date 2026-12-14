-- W1
select membership, count(*) as trips, round(sum(cost), 2) as total
from members m
join trips t on t.member_id = m.member_id
group by membership
order by trips desc;

-- W2
select first_name, last_name, count(*) as trips
from members m
join trips t on t.member_id = m.member_id
group by m.member_id
having count(*) > 10
order by trips desc, last_name;

-- W3
select t.trip_id, m.last_name, s.name, duration_mins
from trips t
join members m on m.member_id = t.member_id
join stations s on s.station_id = t.start_station
where duration_mins > 60
order by duration_mins desc;

-- W4
select s.name, count(*) as trips
from stations s
join trips t on t.start_station = s.station_id
where start_time like '2026-11%'
group by s.station_id
having count(*) > 5
order by trips desc, s.name;

-- W5
select m.last_name, round(sum(cost), 2) as total
from members m
join trips t on t.member_id = m.member_id
join bikes b on b.bike_id = t.bike_id
where b.bike_type = 'electric'
group by m.member_id
having sum(cost) > 50
order by total desc;
