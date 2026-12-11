-- Weather

create table stg_weather as 
select * from raw_weather 
where rowid in (select min(rowid) from raw_weather group by weather_date);




update stg_weather set precip_in = null where precip_in < 0;

update stg_weather set conditions = lower(trim(conditions ));

-- Bikes

create table stg_bikes as select 
bike_id, 
case when lower(trim(bike_type)) in ('electric', 'e-bike')
then 'electric' else 'classic' end as bike_type,
purchase_date, status
from raw_bikes;



-- Trips


create table stg_trips as select * from raw_trips;

-- fix rider types

update stg_trips set member_type = lower(trim(member_type))

-- date formatting
update stg_trips
set start_time = substr(start_time,7,4)||'-'||substr(start_time,1,2)||'-'||
                 substr(start_time,4,2)||' '||substr(start_time,12,5)||':00'
where start_time like '%/%';

update stg_trips
set end_time = substr(end_time,7,4)||'-'||substr(end_time,1,2)||'-'||
                 substr(end_time,4,2)||' '||substr(end_time,12,5)||':00'
where end_time like '%/%';

select * from stg_trips where end_time like '%/%'

update stg_trips 
set end_station_id = 0
where end_station_id is null or end_station_id = '';


update stg_trips 
set duration_sec = cast(round(julianday(end_time) - JULIANDAY(start_time)*86400) as integer);

--delete from stg_trips where duration_sec < 0

delete from stg_trips where end_station_id = 900 or start_station_id = 900;





