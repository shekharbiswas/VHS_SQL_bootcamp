insert into fact_trips (trip_id, date_key, start_hour, rider_key, bike_key,
                        start_station_key, end_station_key,
                        start_time, end_time, duration_sec)
select s.trip_id,
       cast(strftime('%Y%m%d', s.start_time) as integer),
       cast(strftime('%H', s.start_time) as integer),
       case s.member_type when 'member' then 1 when 'casual' then 2 else 3 end,
       coalesce(b.bike_key, 0),
       coalesce(st.station_key, 0),
       coalesce(en.station_key, 0),
       s.start_time, s.end_time, s.duration_sec
from stg_trips s
left join dim_bike    b  on b.bike_key     = s.bike_id
left join dim_station st on st.station_key = s.start_station_id
left join dim_station en on en.station_key = s.end_station_id
where s.duration_sec between 60 and 86400
and strftime('%Y%m%d', s.start_time) is not null;




-- dim rider

insert into dim_rider values (1,'member'), (2,'casual'), (3,'unknown');

-- dim date

insert into dim_date select 

cast(strftime('%m%d', c.calendar_date) as integer),
c.calendar_date, c.year, c.month, c.month_name, c.day_name,
c.is_weekend, c.is_holiday, c.holiday_name, c.season, 
w.temp_high_f, w.temp_low_f, w.precip_in, w.conditions,
case when  w.precip_in is null then 'unknown'
when w.precip_in > 0 and w.temp_high_f <= 34 then 'snow'
when w.precip_in > 0.1 then 'rain'
when w.precip_in > 0 then 'light rain'
else 'dry' end
from raw_calendar c
left join stg_weather w on w.weather_date = c.calendar_date ;




-- dim_station


insert into dim_station 
select station_id, trim(station_name), zone,
       nullif(latitude, 0), nullif(longitude, 0), capacity, install_date
from raw_stations
where station_id <> 900;

-- dim bike

insert into dim_bike
select bike_id, bike_type, purchase_date, status
from stg_bikes;

insert into dim_bike (bike_key, bike_type) values (0, 'unknown');
