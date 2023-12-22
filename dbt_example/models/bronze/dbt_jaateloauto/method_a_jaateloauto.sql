


WITH raw_source AS (
SELECT *
FROM read_json('../data/datalake/staging/jaateloauto/*/*.json',
                format='newline_delimited',  -- Compare to 'array' format: https://duckdb.org/docs/data/json/overview.html               
                columns={                    
                    truckId: 'SMALLINT',                    
                    departureDate: 'DATE',                    
                    operatorId: 'INT',                    
                    operatorFullname: 'STRING',                    
                    runningCurrently: 'BOOLEAN',                    
                    "version": 'BIGINT',                    
                    timetableType: 'STRING',                    
                    timetableRows: 'JSON[]'                
                })
)
SELECT    
    {{         
        dbt_utils.generate_surrogate_key(['truckId', 'departureDate', 'operatorId'])    
    }} as route_sk,    
    *
FROM raw_source