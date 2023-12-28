

WITH raw_data AS (
SELECT *
FROM read_json('../data_vr/datalake/bronze/*.json',
  format='newline_delimited',
  columns={
    trainNumber: 'INT',
    departureDate: 'DATE',
    operatorUICCode: 'INT',
    operatorShortCode: 'STRING',
    trainType: 'STRING',
    trainCategory: 'STRING',
    commuterLineID: 'STRING',
    runningCurrently: 'BOOLEAN',
    cancelled: 'BOOLEAN',
    deleted: 'BOOLEAN',
    version: 'INT',
    timetableType: 'STRING'
  })
)

SELECT
    {{ 
        dbt_utils.generate_surrogate_key(['trainNumber', 'departureDate', 'operatorUICCode'])
    }} as train_sk,
  *
FROM raw_data
