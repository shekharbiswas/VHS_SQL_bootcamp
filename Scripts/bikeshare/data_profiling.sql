-- difference in rider types? ( spelling) - lower, trim

select member_type, count(*) as trips
from raw_trips
group by member_type 
order by trips desc;


select DISTINCT member_type from raw_trips;


-- bike types ? map all bikes to electric / classic

select bike_type, count(*) from raw_bikes group by bike_type; 

-- timestamps issue : convert to YYYY-MM-DD

select * from raw_trips where start_time like '%/%'

-- missing end stations id // 540 records missing , we set 'Unknown'

select * from raw_trips where end_station_id = '';

-- duration ? rebuild from start and end time , drop whats invalid -- drop false alerts

select * from raw_trips where duration_sec < 0 and start_time < end_time

select count(*) from raw_trips where duration_sec > 0 and duration_sec < 60

-- end station 900? - drop because they are staff not customers

select * from raw_trips where end_station_id = 900 or start_station_id = 900

-- four precipitation values are negative - set to NULL

select * from raw_weather where precip_in < 0

-- two stations don’t have real coordinates in raw-stations - NULL in the raw_staions
select * from raw_trips where end_station_id = 11  or start_station_id = 11


-- weather daily, conditions cases - TRIM LOWER

select conditions, count(*) from raw_weather group by conditions 

-- same start end station- possible? round trip back

select * from raw_trips where end_station_id = start_station_id 


-- Duplicate weather dates? 2024-04-25/ 2024-10-16 - 2 entries for each

select weather_date, count(*) as c
from raw_weather 
group by weather_date
having c > 1

select * from raw_weather where weather_date  = '2024-04-25' or weather_date  = '2024-10-16'
