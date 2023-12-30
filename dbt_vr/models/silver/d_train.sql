
-- exploded: Laajentaa aikataulurivin alkuperäisen taulukon tietueiksi

WITH exploded AS (
SELECT 
    train_sk,
    trainNumber,
    operatorUICCode,
    operatorShortCode,
    trainType,
    trainCategory,
    commuterLineID,
    runningCurrently,
    cancelled,
    deleted,
    version,
    timetableType,
    timetableAcceptanceDate,
    unnest(timetableRows) as timetable_row
FROM {{ source('polars_vr','bronze_load_b') }}
),

--defined: Muuntaa timetable_row-rakenteen taulukoksi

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
            liveEstimateTime TIMESTAMP,
            estimateSource STRING,
            unknownDelay BOOLEAN,
            actualTime TIMESTAMP,
            differenceInMinutes INT,
            causes STRUCT(
                passengerTerm STRUCT(
                    fi STRING, 
                    en STRING, 
                    sv STRING),
                categoryCode STRING,
                categoryName STRING,
                validFrom DATE,
                validTo DATE,
                id INT,
                detailedCategoryCode STRING,
                detailedCategoryName STRING,
                thirdCategoryCode STRING,
                thirdCategoryName STRING,                    
                description STRING,
                thirdCategoryCodeId INT,                   
                categoryCodeId INT, 
                detailedCategoryCodeId INT             
            )[],
            trainNumber INT,
            trainReady STRUCT(source STRING, accepted BOOLEAN, timestamp TIMESTAMP)
        ) as timetable_struct
    FROM exploded
),

--numbered: numeroi aikataulurivit järjestyksessä: ajan mukaan

numbered AS (
SELECT
    trainNumber as train_id,
    operatorUICCode as operator_id,
    operatorShortCode as operator_name,
    timetableType as timetable_type,
    ROW_NUMBER() OVER (PARTITION BY trainNumber ORDER BY timetable_struct.scheduledTime) as row_number,
    timetable_struct.stationUICCode as station_id,
    timetable_struct.stationShortCode as station_name,
FROM defined
),

--as_list: listat asemista järjestettynä ajan mukaan

as_list AS (
SELECT
    train_id,
    operator_id,
    operator_name,
    timetable_type,
    LIST(station_id) OVER (PARTITION BY train_id ORDER BY row_number) as list_station_ids,
    LIST(station_name) OVER (PARTITION BY train_id ORDER BY row_number) as list_station_names
FROM numbered
WHERE row_number % 2
)

--Select: yhteenveto asemista ja juniin liittyvistä tiedoista

SELECT 
    train_id,
    FIRST(operator_id) as operator_id,
    FIRST(operator_name) as operator_name,
    FIRST(timetable_type) as timetable_type,
    MAX(list_station_ids) as station_ids,
    MAX(list_station_names) as station_names,
    ARRAY_TO_STRING(MAX(list_station_names), '-') as station_names_string
FROM as_list
GROUP BY ALL