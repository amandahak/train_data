WITH exploded AS(
    SELECT
        route_sk,
        UNNEST(timetableRows) as timetable_row
    FROM {{ ref('method_a_jaateloauto') }}
),


defined AS (
    SELECT
        route_sk,
        timetable_row::STRUCT(
            truck_id INT,
            stop_name STRING,
            stop_id INT,
            stop_direction STRING,
            scheduledTime TIMESTAMP,
            actualTime TIMESTAMP,
            differenceInMinutes FLOAT,
            latenessCauses STRUCT(latenessId INT, latenessName STRING)[]
        ) as timetable_struct
    FROM exploded
),

flattened AS (

SELECT
    md5(route_sk || timetable_struct.truck_id || timetable_struct.stop_id) as stop_sk,
    route_sk,
    timetable_struct.* 
FROM defined
)

SELECT 
    stop_sk,
    FIRST(truck_id) as truck_id,
    FIRST(stop_id) as station_id,
    FIRST(stop_name) as station_name,
    MAX(CASE WHEN stop_direction = 'ARRIVAL' THEN differenceInMinutes END) AS arrival_lateness,
    MAX(CASE WHEN stop_direction = 'DEPARTURE' THEN differenceInMinutes END) AS departure_lateness,
    FIRST(CASE WHEN stop_direction = 'ARRIVAL' THEN scheduledTime END) AS arrival_schedule,
    FIRST(CASE WHEN stop_direction = 'DEPARTURE' THEN scheduledTime END) AS departure_schedule,
    MAX(CASE WHEN stop_direction = 'ARRIVAL' THEN actualTime END) AS arrival_actual,
    MAX(CASE WHEN stop_direction = 'DEPARTURE' THEN actualTime END) AS departure_actual,
    FLATTEN(LIST(latenessCauses)) as lateness_causes
FROM flattened
GROUP BY stop_sk