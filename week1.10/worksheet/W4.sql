select s.name, count(*) as trips
from stations s
join trips t on t.start_station = s.station_id
where start_time like '2026-11%'
group by s.station_id
having count(*) > 5
order by trips desc, s.name;
