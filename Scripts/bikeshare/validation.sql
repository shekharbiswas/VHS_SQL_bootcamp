-- top 5 start stations

SELECT station_name, COUNT(*) AS trips
FROM fact_trips
JOIN dim_station ON station_key = start_station_key
WHERE station_key <> 0
GROUP BY station_name
ORDER BY trips DESC
LIMIT 5;

-- check rows

SELECT (SELECT COUNT(*) FROM raw_trips) AS raw_rows,
       (SELECT COUNT(*) FROM stg_trips) AS staged_rows,
       (SELECT COUNT(*) FROM fact_trips) AS fact_rows;