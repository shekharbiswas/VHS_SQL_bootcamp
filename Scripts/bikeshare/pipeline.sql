select name from sqlite_master
where type = 'table' and (name like 'raw_%' or name like 'stg_%' or name like 'dim_%' or name like 'fact_%')
order by name;


PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS pipeline_run (
  run_id INTEGER PRIMARY KEY AUTOINCREMENT, started_at TEXT NOT NULL,
  finished_at TEXT, status TEXT NOT NULL, fact_rows INTEGER);

CREATE TABLE IF NOT EXISTS check_log (
  check_id INTEGER PRIMARY KEY AUTOINCREMENT, run_id INTEGER NOT NULL,
  check_name TEXT NOT NULL, expected INTEGER, actual INTEGER,
  status TEXT NOT NULL, checked_at TEXT NOT NULL);

INSERT INTO pipeline_run (started_at, status) VALUES (datetime('now'), 'started');


-- select * from pipeline_run

BEGIN;

-- Drop old copies, fact first because it points to the dims
DROP TABLE IF EXISTS fact_trips;
DROP TABLE IF EXISTS dim_date;
DROP TABLE IF EXISTS dim_station;
DROP TABLE IF EXISTS dim_bike;
DROP TABLE IF EXISTS dim_rider;
DROP TABLE IF EXISTS stg_trips;
DROP TABLE IF EXISTS stg_weather;
DROP TABLE IF EXISTS stg_bikes;


CREATE TABLE stg_trips AS SELECT * FROM raw_trips;

-- rider spelling
UPDATE stg_trips SET member_type = lower(trim(member_type));

-- timestamps to YYYY-MM-DD
UPDATE stg_trips
SET start_time = substr(start_time,7,4)||'-'||substr(start_time,1,2)||'-'||
                 substr(start_time,4,2)||' '||substr(start_time,12,5)||':00'
WHERE start_time LIKE '%/%';

UPDATE stg_trips
SET end_time = substr(end_time,7,4)||'-'||substr(end_time,1,2)||'-'||
               substr(end_time,4,2)||' '||substr(end_time,12,5)||':00'
WHERE end_time LIKE '%/%';

-- missing end station: 0 = Unknown
UPDATE stg_trips SET end_station_id = 0
WHERE end_station_id IS NULL OR end_station_id = '';

-- rebuild duration, then drop invalid ones
UPDATE stg_trips
SET duration_sec = CAST(ROUND((julianday(end_time) - julianday(start_time)) * 86400) AS INTEGER);

DELETE FROM stg_trips
WHERE duration_sec IS NULL OR duration_sec < 60 OR duration_sec > 86400;

-- staff trips
DELETE FROM stg_trips WHERE start_station_id = 900 OR end_station_id = 900;

-- CLEAN LAYER: stg_weather
CREATE TABLE stg_weather AS
SELECT * FROM raw_weather
WHERE rowid IN (SELECT MIN(rowid) FROM raw_weather GROUP BY weather_date);

UPDATE stg_weather SET precip_in = NULL WHERE precip_in < 0;
UPDATE stg_weather SET conditions = lower(trim(conditions));

-- STAR: tables
CREATE TABLE dim_date (
  date_key INTEGER PRIMARY KEY, full_date TEXT NOT NULL,
  year INTEGER, month INTEGER, month_name TEXT, day_name TEXT,
  is_weekend INTEGER, is_holiday INTEGER, holiday_name TEXT, season TEXT,
  temp_high_f REAL, temp_low_f REAL, precip_in REAL, conditions TEXT, weather_type TEXT);

CREATE TABLE dim_station (
  station_key INTEGER PRIMARY KEY, station_name TEXT NOT NULL,
  zone TEXT, latitude REAL, longitude REAL, capacity INTEGER, install_date TEXT);

CREATE TABLE dim_bike (
  bike_key INTEGER PRIMARY KEY, bike_type TEXT NOT NULL, purchase_date TEXT, status TEXT);

CREATE TABLE dim_rider (rider_key INTEGER PRIMARY KEY, rider_type TEXT NOT NULL);

CREATE TABLE fact_trips (
  trip_key INTEGER PRIMARY KEY AUTOINCREMENT,
  trip_id INTEGER NOT NULL,
  date_key INTEGER NOT NULL REFERENCES dim_date (date_key),
  start_hour INTEGER NOT NULL,
  rider_key INTEGER NOT NULL REFERENCES dim_rider (rider_key),
  bike_key INTEGER NOT NULL REFERENCES dim_bike (bike_key),
  start_station_key INTEGER NOT NULL REFERENCES dim_station (station_key),
  end_station_key INTEGER NOT NULL REFERENCES dim_station (station_key),
  start_time TEXT, end_time TEXT,
  duration_sec INTEGER NOT NULL CHECK (duration_sec BETWEEN 60 AND 86400));

-- STAR: dimensions
INSERT INTO dim_rider VALUES (1,'member'), (2,'casual'), (3,'unknown');

INSERT INTO dim_bike
SELECT bike_id,
       CASE WHEN lower(trim(bike_type)) IN ('electric','e-bike') THEN 'electric' ELSE 'classic' END,
       purchase_date, status
FROM raw_bikes;
INSERT INTO dim_bike (bike_key, bike_type) VALUES (0, 'unknown');

INSERT INTO dim_station
SELECT station_id, trim(station_name), zone,
       NULLIF(latitude,0), NULLIF(longitude,0), capacity, install_date
FROM raw_stations
WHERE station_id <> 900;
INSERT INTO dim_station (station_key, station_name) VALUES (0, 'Unknown');

INSERT INTO dim_date
SELECT CAST(strftime('%Y%m%d', c.calendar_date) AS INTEGER),
       c.calendar_date, c.year, c.month, c.month_name, c.day_name,
       c.is_weekend, c.is_holiday, c.holiday_name, c.season,
       w.temp_high_f, w.temp_low_f, w.precip_in, w.conditions,
       CASE WHEN w.precip_in IS NULL THEN 'unknown'
            WHEN w.precip_in > 0 AND w.temp_high_f <= 34 THEN 'snow'
            WHEN w.precip_in > 0.1 THEN 'rain'
            WHEN w.precip_in > 0 THEN 'light rain'
            ELSE 'dry' END
FROM raw_calendar c
LEFT JOIN stg_weather w ON w.weather_date = c.calendar_date;

-- STAR: fact, last
INSERT INTO fact_trips (trip_id, date_key, start_hour, rider_key, bike_key,
                        start_station_key, end_station_key, start_time, end_time, duration_sec)
SELECT s.trip_id,
       CAST(strftime('%Y%m%d', s.start_time) AS INTEGER),
       CAST(strftime('%H', s.start_time) AS INTEGER),
       CASE s.member_type WHEN 'member' THEN 1 WHEN 'casual' THEN 2 ELSE 3 END,
       COALESCE(b.bike_key, 0), COALESCE(st.station_key, 0), COALESCE(en.station_key, 0),
       s.start_time, s.end_time, s.duration_sec
FROM stg_trips s
LEFT JOIN dim_bike    b  ON b.bike_key     = s.bike_id
LEFT JOIN dim_station st ON st.station_key = s.start_station_id
LEFT JOIN dim_station en ON en.station_key = s.end_station_id
ORDER BY s.trip_id;

COMMIT;


select count(*) from raw_weather where precip_in < 0;   -- 4, raw still dirty
select count(*) from stg_weather where precip_in < 0;   -- 0, clean
select weather_date, count(*) c from stg_weather group by weather_date having c > 1;   -- no rows
select distinct member_type from stg_trips;


begin;
delete from fact_trips;

select count(*) from fact_trips;
rollback;


CREATE VIEW pipeline_checks AS
SELECT 'fact rows = stg trips' AS check_name,
       (SELECT COUNT(*) FROM stg_trips) AS expected,
       (SELECT COUNT(*) FROM fact_trips) AS actual
UNION ALL SELECT 'duplicate trip_id in fact_trips', 0,
       (SELECT COUNT(*) FROM (SELECT trip_id FROM fact_trips GROUP BY trip_id HAVING COUNT(*) > 1))
UNION ALL SELECT 'duplicate dates in stg_weather', 0,
       (SELECT COUNT(*) FROM (SELECT weather_date FROM stg_weather GROUP BY weather_date HAVING COUNT(*) > 1))
UNION ALL SELECT 'negative precipitation in stg_weather', 0,
       (SELECT COUNT(*) FROM stg_weather WHERE precip_in < 0)
UNION ALL SELECT 'orphan end_station_key in fact_trips', 0,
       (SELECT COUNT(*) FROM fact_trips WHERE end_station_key NOT IN (SELECT station_key FROM dim_station));



INSERT INTO check_log (run_id, check_name, expected, actual, status, checked_at)
SELECT (SELECT MAX(run_id) FROM pipeline_run), check_name, expected, actual,
       CASE WHEN expected = actual THEN 'PASS' ELSE 'FAIL' END, datetime('now')
FROM pipeline_checks;


UPDATE pipeline_run
SET finished_at = datetime('now'),
    status = CASE WHEN EXISTS (SELECT 1 FROM check_log
                               WHERE run_id = (SELECT MAX(run_id) FROM pipeline_run) AND status = 'FAIL')
                  THEN 'failed checks' ELSE 'passed' END,
    fact_rows = (SELECT COUNT(*) FROM fact_trips)
WHERE run_id = (SELECT MAX(run_id) FROM pipeline_run);

select check_name, expected, actual, status
from check_log where run_id = (select max(run_id) from pipeline_run);


select * from pipeline_run;


select count(*) from raw_trips;
