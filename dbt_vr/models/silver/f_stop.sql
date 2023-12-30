
--luodaan väliaikaiset taulut eri vaiheille

--exploded: Laajentaa aikataulurivin alkuperäisen taulukon tietueiksi

WITH exploded AS (
    SELECT
        train_sk,
        UNNEST(timetableRows) as timetable_row
    FROM {{ source('polars_vr','bronze_load_b') }}
),

--defined: Muuntaa timetable_row -rakenteen taulukoksi
defined AS (
    SELECT
        train_sk,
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

--flattened: Luodaan taulu, jossa jokainen asema on omalla rivillään ja jokaisella rivillä on tieto asemasta ja junasta
flattened AS (
    SELECT 
        md5(train_sk || timetable_struct.trainNumber || timetable_struct.stationShortCode) as stop_sk,
        train_sk,
        timetable_struct.*
    FROM defined
)

--SELECT: kooste asemista ja juniin liittyvistä tiedoista 

SELECT
    stop_sk,
    FIRST(trainNumber) as train_id,
    FIRST(stationUICCode) as station_id,
    FIRST(stationShortCode) as station_name,
    MAX(CASE WHEN type = 'ARRIVAL' THEN differenceInMinutes END) AS arrival_lateness,
    MAX(CASE WHEN type = 'DEPARTURE' THEN differenceInMinutes END) AS departure_lateness,
    FIRST(CASE WHEN type = 'ARRIVAL' THEN scheduledTime END) AS arrival_schedule,
    FIRST(CASE WHEN type = 'DEPARTURE' THEN scheduledTime END) AS departure_schedule,
    MAX(CASE WHEN type = 'ARRIVAL' THEN actualTime END) AS arrival_actual,
    MAX(CASE WHEN type = 'DEPARTURE' THEN actualTime END) AS departure_actual
    
FROM flattened
GROUP BY ALL