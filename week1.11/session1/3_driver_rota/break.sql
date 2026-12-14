-- Week 1.11, Session 1, Task 3: breaking the driver rota into normalised tables
-- Run against copy_for_breaking.db, never against driver_rota.db.
--
-- The flat table repeats itself on every shift. Working out which column
-- belongs to which entity is the whole exercise:
--
--   driver_id, driver_name, driver_phone, vehicle_reg, vehicle_type  -> DRIVER
--   zones_covered                                                    -> DRIVER
--        (check the data: the same zone has different zones_covered values,
--         so it cannot belong to the zone - it describes the driver's patch)
--   zone, zone_manager, mgr_phone                                    -> ZONE
--        (check the data: every zone has exactly one manager/phone pair)
--   driver_id + shift_date + zone                                    -> SHIFT
--
-- zones_covered also holds several zones in one cell, which breaks 1NF;
-- noted at the end rather than fixed here.

-- ------------------------------------------------------------
-- 0. Look at the starting point
-- ------------------------------------------------------------
SELECT COUNT(*)                  AS shift_rows,
       COUNT(DISTINCT driver_id) AS distinct_drivers,
       COUNT(DISTINCT zone)      AS distinct_zones
FROM driver_rota;

-- 15 shifts, 6 drivers, 5 zones: most of the table is redundancy.

-- Prove which column belongs to which entity:
-- this returns MORE THAN ONE row per zone, so zones_covered is not a zone attribute.
SELECT zone, zones_covered, COUNT(*)
FROM driver_rota
GROUP BY zone, zones_covered
ORDER BY zone;

-- this returns exactly ONE row per zone, so manager/phone are zone attributes.
SELECT zone, zone_manager, mgr_phone, COUNT(DISTINCT zone_manager) AS managers
FROM driver_rota
GROUP BY zone
ORDER BY zone;

-- ------------------------------------------------------------
-- 1. Drivers: one row per driver (including their coverage)
-- ------------------------------------------------------------
CREATE TABLE drivers (
    driver_id     INTEGER PRIMARY KEY,
    driver_name   TEXT    NOT NULL,
    driver_phone  TEXT,
    vehicle_reg   TEXT,
    vehicle_type  TEXT,
    zones_covered TEXT
);

INSERT INTO drivers (driver_id, driver_name, driver_phone, vehicle_reg, vehicle_type, zones_covered)
SELECT DISTINCT driver_id, driver_name, driver_phone, vehicle_reg, vehicle_type, zones_covered
FROM driver_rota
ORDER BY driver_id;

-- 15 shift rows collapse to 6 driver rows because those columns never
-- change for a given driver.

-- ------------------------------------------------------------
-- 2. Zones: one row per zone
-- ------------------------------------------------------------
CREATE TABLE zones (
    zone         TEXT PRIMARY KEY,
    zone_manager TEXT,
    mgr_phone    TEXT
);

INSERT INTO zones (zone, zone_manager, mgr_phone)
SELECT DISTINCT zone, zone_manager, mgr_phone
FROM driver_rota
ORDER BY zone;

-- 5 rows: one per zone, each manager stored once instead of once per shift.

-- ------------------------------------------------------------
-- 3. Rota: one row per shift, joined by foreign keys
-- ------------------------------------------------------------
CREATE TABLE rota (
    driver_id  INTEGER NOT NULL,
    shift_date TEXT    NOT NULL,
    zone       TEXT    NOT NULL,
    PRIMARY KEY (driver_id, shift_date),
    FOREIGN KEY (driver_id) REFERENCES drivers(driver_id),
    FOREIGN KEY (zone)      REFERENCES zones(zone)
);

INSERT INTO rota (driver_id, shift_date, zone)
SELECT driver_id, shift_date, zone
FROM driver_rota
ORDER BY shift_date, driver_id;

-- ------------------------------------------------------------
-- 4. Check nothing was lost or duplicated
-- ------------------------------------------------------------
SELECT (SELECT COUNT(*) FROM driver_rota) AS original_shifts,
       (SELECT COUNT(*) FROM rota)        AS rota_shifts,
       (SELECT COUNT(*) FROM drivers)     AS driver_rows,
       (SELECT COUNT(*) FROM zones)       AS zone_rows;

-- 15 = 15, plus 6 drivers and 5 zones. Every shift survives exactly once.

-- ------------------------------------------------------------
-- 5. The payoff: rebuild the original view from the three tables
-- ------------------------------------------------------------
SELECT r.shift_date,
       d.driver_name,
       d.vehicle_type,
       d.zones_covered,
       r.zone,
       z.zone_manager,
       z.mgr_phone
FROM rota r
JOIN drivers d
  ON d.driver_id = r.driver_id
JOIN zones z
  ON z.zone = r.zone
ORDER BY r.shift_date, d.driver_name;

-- Same information as the flat table, with each fact written down once.

-- ------------------------------------------------------------
-- 6. Now try to break it (on the copy only)
-- ------------------------------------------------------------
-- Unknown driver: refused by the foreign key.
-- INSERT INTO rota (driver_id, shift_date, zone) VALUES (999, '2026-12-09', 'Headingley');

-- Unknown zone: refused by the foreign key.
-- INSERT INTO rota (driver_id, shift_date, zone) VALUES (3, '2026-12-09', 'Atlantis');

-- Same driver twice on one day: refused by the primary key.
-- INSERT INTO rota (driver_id, shift_date, zone) VALUES (3, '2026-12-01', 'Hyde Park');

-- Two different managers for one zone: impossible now, because zone is the key.
-- INSERT INTO zones (zone, zone_manager, mgr_phone) VALUES ('Headingley', 'Someone Else', '000');

-- Delete a driver who still has shifts: refused while the rota rows exist.
-- DELETE FROM drivers WHERE driver_id = 3;

-- In the flat table none of those mistakes could be prevented, because
-- nothing in it was a key. That is the argument for normalising.

-- ------------------------------------------------------------
-- 7. Still not 1NF: zones_covered
-- ------------------------------------------------------------
-- 'Headingley, Hyde Park' is a list in a single cell, so it cannot be
-- queried with = or joined. The complete fix is a fourth table:
--
--   CREATE TABLE driver_zones (
--       driver_id INTEGER NOT NULL,
--       zone      TEXT    NOT NULL,
--       PRIMARY KEY (driver_id, zone),
--       FOREIGN KEY (driver_id) REFERENCES drivers(driver_id),
--       FOREIGN KEY (zone)      REFERENCES zones(zone)
--   );
--
-- and zones_covered is dropped from drivers. Left as an exercise here so
-- the fix is visible rather than silently skipped.
