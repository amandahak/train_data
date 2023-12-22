WITH exploded AS (
SELECT
    route_sk,
    truckId,
    operatorId,
    operatorFullname,
    runningCurrently,
    timetableType,
    unnest(timetableRows) as timetable_row
FROM {{ ref('method_a_jaateloauto') }}
),

defined AS (
SELECT    
    * EXCLUDE (timetable_row),
    timetable_row::STRUCT(
        truck_id INT,
        stop_name STRING,
        stop_id INT,
        stop_direction STRING,
        scheduledTime STRING,
        actualTime TIMESTAMP,
        differenceInMinutes INT,
        latenessCauses STRUCT(latenessId INT, latenessName STRING)[]
    ) as timetable_struct
FROM exploded
),

numbered AS (
SELECT
    truckId as truck_id,
    operatorId as operator_id,
    operatorFullname as operator_fullname,
    timetableType as timetable_type,
    ROW_NUMBER() OVER (PARTITION BY truck_id ORDER BY timetable_struct.scheduledTime) as row_number,
    timetable_struct.stop_id as stop_id,
    timetable_struct.stop_name as stop_name,
FROM defined
),

as_list AS (
SELECT
    truck_id,
    operator_id,
    operator_fullname,
    timetable_type,
    LIST(stop_id) OVER (PARTITION BY truck_id ORDER BY row_number) as list_stop_ids,
    LIST(stop_name) OVER (PARTITION BY truck_id ORDER BY row_number) as list_stop_names
FROM numbered
WHERE row_number % 2
)

SELECT
    truck_id,
    FIRST(operator_id) as operator_id,
    FIRST(operator_fullname) as operator_fullname,
    FIRST(timetable_type) as timetable_type,
    MAX(list_stop_ids) as stop_ids,
    MAX(list_stop_names) as stop_names,
    ARRAY_TO_STRING(MAX(list_stop_names), '-') as stop_names_string
FROM as_list
GROUP BY ALL
