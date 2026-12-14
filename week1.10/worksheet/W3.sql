select t.trip_id, m.last_name, s.name, duration_mins
from trips t
join members m on m.member_id = t.member_id
join stations s on s.station_id = t.start_station
where duration_mins > 60
order by duration_mins desc;
