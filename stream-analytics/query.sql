WITH Aggregates AS (
    SELECT
        location,
        System.Timestamp() AS window_end,
        AVG(ice_thickness_cm) AS avg_ice_thickness,
        AVG(surface_temperature_c) AS avg_surface_temperature,
        MIN(ice_thickness_cm) AS min_ice_thickness,
        MAX(ice_thickness_cm) AS max_ice_thickness,
        MIN(surface_temperature_c) AS min_surface_temperature,
        MAX(surface_temperature_c) AS max_surface_temperature,
        MAX(snow_accumulation_cm) AS max_snow_accumulation,
        AVG(external_temperature_c) AS avg_external_temperature,
        COUNT(*) AS reading_count
    FROM [CST8916-Final-Hub]
    TIMESTAMP BY timestamp
    GROUP BY
        location,
        TumblingWindow(Duration(minute, 5))
)

SELECT
    CONCAT(
    location,
    '-',
    CAST(window_end AS nvarchar(max))
) AS id,

    location,
    window_end,

    ROUND(avg_ice_thickness, 2) AS avg_ice_thickness,
    ROUND(avg_surface_temperature, 2) AS avg_surface_temperature,
    ROUND(max_snow_accumulation, 2) AS max_snow_accumulation,
    ROUND(avg_external_temperature, 2) AS avg_external_temperature,
    reading_count,

    CASE
        WHEN avg_ice_thickness >= 30
         AND avg_surface_temperature <= -2
            THEN 'Safe'
        WHEN avg_ice_thickness >= 25
         AND avg_surface_temperature <= 0
            THEN 'Caution'
        ELSE 'Unsafe'
    END AS safety_status
INTO [SensorAggregations]
FROM Aggregates

SELECT
    location,
    window_end,
    avg_ice_thickness,
     min_ice_thickness,
     max_ice_thickness,
    avg_surface_temperature,
    min_surface_temperature,
    max_surface_temperature,
     max_snow_accumulation,
    avg_external_temperature,
    reading_count
INTO [historical-data]
FROM Aggregates