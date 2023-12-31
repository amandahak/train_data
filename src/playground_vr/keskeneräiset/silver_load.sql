WITH exploded AS (
SELECT
    train_sk,
    trainNumber,
    operatorUICCode,
    operatorShortCode,
    trainType,
    trainCategory,
    runningCurrently,
    timetableType,
    unnest(timetableRows) as timetable_row
FROM {{ ref('bronze_load') }}
),

-- defined CTE: Muuntaa timetable_row-rakenteen taulukoksi
defined AS (
SELECT
  * EXCLUDE (timetable_row),
  timetable_row::STRUCT(
    stationShortCode STRING,
    stationUICCode INT,
    countryCode STRING,
    type STRING,
    trainStopping BOOLEAN,
    commercialStop BOOLEAN,
    commercialTrack STRING,
    cancelled BOOLEAN,
    scheduledTime TIMESTAMP,
    liveEstimateTime STRING,
    estimateSource STRING,
    unknownDelay BOOLEAN,
    actualTime STRING,
    differenceInMinutes INT,
    causes STRUCT(
      --passengerTerm STRUCT(
        --fi STRING,
        --en STRING,
        --sv STRING),
      categoryCode STRING,
      categoryName STRING,
      validFrom STRING,
      validTo STRING,
      id INT32,
      detailedCategoryCode STRING,
      detailedCategoryName STRING,
      thirdCategoryCode STRING,
      thirdCategoryName STRING,
      description STRING,
      thirdCategoryCodeId INT32,
      categoryCodeId INT32,
      detailedCategoryCodeId INT             
    )[],
    trainNumber INT,
    trainReady STRUCT(source STRING, accepted BOOLEAN, timestamp TIMESTAMP) 
  ) as timetable_struct
FROM exploded
),

numbered AS (
  SELECT
    train_sk,
    ROW_NUMBER() OVER (PARTITION BY train_sk ORDER BY timetable_struct.scheduledTime) as row_number,
    timetable_struct.stationUICCode as stop_id,
    timetable_struct.stationShortCode as stop_name
  FROM defined
),

as_list AS (
  SELECT
    train_sk,
    LIST(stop_id) OVER (PARTITION BY train_sk ORDER BY row_number) as list_stop_ids,
    LIST(stop_name) OVER (PARTITION BY train_sk ORDER BY row_number) as list_stop_names
  FROM numbered
)

SELECT
  train_sk,
  MAX(list_stop_ids) as stop_ids,
  MAX(list_stop_names) as stop_names,
  ARRAY_TO_STRING(MAX(list_stop_names), '-') as stop_names_string
FROM as_list
GROUP BY train_sk