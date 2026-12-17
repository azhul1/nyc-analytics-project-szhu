-- Crash severity dimension
-- Grain: one row per distinct crash severity level
-- Surrogate keys are generated automatically using dbt_utils

WITH stg_collisions AS (

    SELECT *
    FROM {{ ref('stg_nyc_collisions') }}

),

distinct_severity AS (

    SELECT DISTINCT
        severity_level

    FROM stg_collisions

    WHERE severity_level IS NOT NULL

    UNION DISTINCT

    SELECT 'Unknown' AS severity_level

),

dim_severity AS (

    SELECT

        {{ dbt_utils.generate_surrogate_key([
            'severity_level'
        ]) }} AS severity_key,

        severity_level,

        CASE
            WHEN severity_level = 'Fatal'
                THEN 'Persons killed >= 1, regardless of persons injured'

            WHEN severity_level = 'Multiple Injuries'
                THEN 'Persons killed = 0 and persons injured >= 2'

            WHEN severity_level = 'Single Injury'
                THEN 'Persons killed = 0 and persons injured = 1'

            WHEN severity_level = 'No Injury'
                THEN 'Persons killed = 0 and persons injured = 0'

            ELSE 'Not classified as Fatal, and persons killed or injured is missing'

        END AS severity_description,

        severity_level IN (
            'Single Injury',
            'Multiple Injuries',
            'Fatal'
        ) AS is_injury_or_fatal

    FROM distinct_severity

)

SELECT *
FROM dim_severity