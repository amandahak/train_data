WITH raw_source AS (
    SELECT *
    FROM {{ ref("manual_customers")}}
)
SELECT *
FROM raw_source
