select membership, count(*) as trips, round(sum(cost), 2) as total
from members m
join trips t on t.member_id = m.member_id
group by membership
order by trips desc;
