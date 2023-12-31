WITH raw_source AS (
SELECT *
FROM read_json('../data_vr/datalake/bronze/individual_trains/*/*.json',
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
                    "version": 'BIGINT',                    
                    timetableType: 'STRING',
                    timetableAcceptanceDate: 'STRING',                    
                    timeTableRows: 'JSON[]'                
                })
)
SELECT    
    {{         
        dbt_utils.generate_surrogate_key(['trainNumber', 'departureDate', 'operatorUICCode'])    
    }} as train_sk,    
    *
FROM raw_source