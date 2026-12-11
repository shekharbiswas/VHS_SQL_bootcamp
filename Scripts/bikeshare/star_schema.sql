CREATE TABLE dim_date (
  date_key     INTEGER PRIMARY KEY,
  full_date    TEXT NOT NULL,
  year         INTEGER, month INTEGER, month_name TEXT, day_name TEXT,
  is_weekend   INTEGER, is_holiday INTEGER, holiday_name TEXT, season TEXT,
  temp_high_f  REAL, temp_low_f REAL, precip_in REAL,
  conditions   TEXT, weather_type TEXT
);

CREATE TABLE dim_station (
  station_key  INTEGER PRIMARY KEY,
  station_name TEXT NOT NULL,
  zone         TEXT, latitude REAL, longitude REAL,
  capacity     INTEGER, install_date TEXT
);


CREATE TABLE dim_bike (
  bike_key      INTEGER PRIMARY KEY,
  bike_type     TEXT NOT NULL,
  purchase_date TEXT, status TEXT
);


CREATE TABLE dim_rider (
  rider_key  INTEGER PRIMARY KEY,
  rider_type TEXT NOT NULL
);

CREATE TABLE fact_trips (
  trip_key          INTEGER PRIMARY KEY AUTOINCREMENT,
  trip_id           INTEGER NOT NULL,
  date_key          INTEGER NOT NULL REFERENCES dim_date (date_key),
  start_hour        INTEGER NOT NULL,
  rider_key         INTEGER NOT NULL REFERENCES dim_rider (rider_key),
  bike_key          INTEGER NOT NULL REFERENCES dim_bike (bike_key),
  start_station_key INTEGER NOT NULL REFERENCES dim_station (station_key),
  end_station_key   INTEGER NOT NULL REFERENCES dim_station (station_key),
  start_time        TEXT,
  end_time          TEXT,
  duration_sec      INTEGER NOT NULL CHECK (duration_sec BETWEEN 60 AND 86400)
);