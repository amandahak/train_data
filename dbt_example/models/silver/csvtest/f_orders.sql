{{
    config(
        materialized='view',
        pre_hook=[
            "COPY {{ ref('manual_orders') }} TO \
            '../data/datalake/silver/f_orders.parquet' (FORMAT PARQUET)"
        ]
    )
}}

WITH raw_source AS (
    SELECT *
    FROM read_parquet("C:\Projects\data_alustat_2023\nadinalehtonen\data\datalake\silver\f_orders.parquet")
)
SELECT *
FROM raw_source