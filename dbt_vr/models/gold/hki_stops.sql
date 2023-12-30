--filteröidään dataa f_stop -taulusta (station_name == 'HKI') CTE:hen hki_stops

WITH hki_stops AS (
    SELECT
        stop_sk,
        train_id,
        station_id,
        station_name,
        arrival_lateness,
        departure_lateness,
        arrival_schedule,
        departure_schedule,
        arrival_actual,
        departure_actual
    FROM {{ ref('f_stop') }} --medallion_silver.f_stop
    WHERE station_name = 'HKI'
)
--yhdistetään taulusta d_train ja hki_stops (LEFT JOIN)
SELECT
    dt.train_id,
    dt.operator_id,
    dt.operator_name,
    dt.timetable_type,
    --dt.station_ids,
    dt.station_names,
    dt.station_names_string,
    hs.stop_sk,
    hs.station_id,
    hs.arrival_lateness,
    hs.departure_lateness,
    hs.arrival_schedule,
    hs.departure_schedule,
    hs.arrival_actual,
    hs.departure_actual,
    CASE
        WHEN hs.departure_schedule IS NOT NULL THEN 'Departure'
        WHEN hs.arrival_schedule IS NOT NULL THEN 'Arrival'
        ELSE NULL
    END AS direction
FROM {{ ref('d_train') }} dt --medallion_silver.d_train dt
LEFT JOIN hki_stops hs ON dt.train_id = hs.train_id