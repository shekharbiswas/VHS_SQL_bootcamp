
SELECT 'raw_trips' AS tbl, COUNT(*) AS rows_loaded FROM raw_trips
UNION ALL SELECT 'raw_stations', COUNT(*) FROM raw_stations
UNION ALL SELECT 'raw_bikes', COUNT(*) FROM raw_bikes
UNION ALL SELECT 'raw_weather', COUNT(*) FROM raw_weather
UNION ALL SELECT 'raw_calendar', COUNT(*) FROM raw_calendar;


CREATE TABLE raw_trips (
trip_id INTEGER,
bike_id INTEGER, 
member_type TEXT,
start_time TEXT,
end_time TEXT,
start_station_id INTEGER,
end_station_id INTEGER,
duration_sec INTEGER
);

CREATE TABLE raw_stations (
station_id INTEGER,
station_name TEXT,
zone TEXT,
latitude REAL,
longitude REAL,
capacity INTEGER,
install_date TEXT
);


CREATE TABLE raw_bikes (
bike_id INTEGER,
bike_type TEXT,
purchase_date TEXT,
status TEXT
);


CREATE TABLE raw_weather (
weather_date TEXT,
temp_high_f REAL,
temp_low_f REAL,
precip_in REAL,
wind_mph REAL,
conditions TEXT
);


CREATE TABLE raw_calendar (
calendar_date TEXT,
year INTEGER,
month INTEGER,
month_name TEXT,
day_name TEXT,
is_weekend INTEGER,
is_holiday INTEGER,
holiday_name TEXT,
season TEXT
);
