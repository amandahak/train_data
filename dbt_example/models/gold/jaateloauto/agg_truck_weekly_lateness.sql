WITH helper AS (
    SELECT
        truck_id,
        operator_fullname,
        arrival_schedule,
        arrival_lateness as arrival_lateness_delta,
        departure_lateness as departure_lateness_delta,
        CASE WHEN arrival_lateness > 0 THEN arrival_lateness ELSE 0 END as arrival_lateness,
        CASE WHEN arrival_lateness < 0 THEN arrival_lateness ELSE 0 END as arrival_earliness,
        CASE WHEN departure_lateness > 0 THEN departure_lateness ELSE 0 END as departure_lateness,
        CASE WHEN departure_lateness > 0 THEN departure_lateness ELSE 0 END as departure_earliness,
    FROM {{ ref('f_stop') }}   
    LEFT JOIN {{ ref('d_truck') }} USING (truck_id)
)

SELECT
    truck_id,
    operator_fullname,
    datetrunc('week', arrival_schedule) as week_start_day,
    SUM(departure_lateness) as total_departure_lateness,
    quantile_cont(departure_lateness, 0.50) as departure_50_percentile,
    quantile_cont(departure_lateness, 0.90) as departure_90_percentile,
FROM helper
GROUP BY ALL


--vastsavaa tullaan tarvitsemaan VR:n kanssa