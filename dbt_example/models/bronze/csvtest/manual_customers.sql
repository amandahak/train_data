WITH raw_source AS (
    SELECT *
    FROM read_csv_auto('../data/datalake/staging/csvtest/customers.csv')
)

SELECT * 
FROM raw_source