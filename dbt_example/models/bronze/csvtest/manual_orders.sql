WITH raw_source AS (
    SELECT *
    FROM read_csv_auto('../data/datalake/staging/csvtest/orders.csv')
)

SELECT * 
FROM raw_source