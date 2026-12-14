-- Week 10 Portfolio Task - Aire Bikes
-- Write the query for each question under its marker.

-- W1
-- Trips by membership type: membership, number of trips, total cost (2 dp).
-- Most trips first.
SELECT m.membership,
       COUNT(t.trip_id)          AS trip_count,
       ROUND(SUM(t.cost), 2)     AS total_cost
FROM members m
JOIN trips t
  ON t.member_id = m.member_id
GROUP BY m.membership
ORDER BY trip_count DESC;

-- W2
-- Frequent riders: more than 10 trips. first name, last name, trip count.
-- Most trips first; ties by last name A-Z.
SELECT m.first_name,
       m.last_name,
       COUNT(t.trip_id) AS trip_count
FROM members m
JOIN trips t
  ON t.member_id = m.member_id
GROUP BY m.member_id
HAVING COUNT(t.trip_id) > 10
ORDER BY trip_count DESC, m.last_name ASC;

-- W3
-- Longest trips: duration > 60. trip id, member last name, start station name, duration.
-- Longest first.
SELECT t.trip_id,
       m.last_name,
       s.name AS start_station_name,
       t.duration_mins
FROM trips t
JOIN members m
  ON t.member_id = m.member_id
JOIN stations s
  ON t.start_station = s.station_id
WHERE t.duration_mins > 60
ORDER BY t.duration_mins DESC;

-- W4
-- Busy stations in November 2026: more than 5 trips started there.
-- Station name, trip count. Busiest first; ties by station name A-Z.
SELECT s.name,
       COUNT(t.trip_id) AS trip_count
FROM stations s
JOIN trips t
  ON t.start_station = s.station_id
WHERE t.start_time LIKE '2026-11%'
GROUP BY s.station_id
HAVING COUNT(t.trip_id) > 5
ORDER BY trip_count DESC, s.name ASC;

-- W5
-- Electric bike biggest spenders: total cost on electric bikes over £50.
-- Last name, total (2 dp). Biggest spender first.
SELECT m.last_name,
       ROUND(SUM(t.cost), 2) AS total_spent
FROM members m
JOIN trips t
  ON t.member_id = m.member_id
JOIN bikes b
  ON t.bike_id = b.bike_id
WHERE b.bike_type = 'electric'
GROUP BY m.member_id
HAVING SUM(t.cost) > 50
ORDER BY total_spent DESC;
