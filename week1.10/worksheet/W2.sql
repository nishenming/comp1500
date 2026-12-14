select first_name, last_name, count(*) as trips
from members m
join trips t on t.member_id = m.member_id
group by m.member_id
having count(*) > 10
order by trips desc, last_name;
