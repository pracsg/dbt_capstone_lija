WITH source_data AS (
    SELECT
        CAST(customer_id AS INT) AS customer_id,
        TRIM(first_name) AS customer_first_name,
        TRIM(last_name) AS customer_last_name,
        LOWER(TRIM(email)) AS customer_email,
        CAST(signup_date AS DATE) AS signup_date,
        UPPER(TRIM(city)) AS customer_city,
        UPPER(TRIM(state)) AS customer_state
    FROM {{ source('raw_stg_src', 'customers') }}
),

remove_duplicates AS (
    SELECT
        customer_id,
        customer_first_name,
        customer_last_name,
        customer_email,
        signup_date,
        customer_city,
        customer_state
    FROM source_data
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY customer_id
        ORDER BY signup_date DESC
    ) = 1
)

SELECT
    customer_id,
    customer_first_name,
    customer_last_name,
    customer_email,
    signup_date,
    customer_city,
    customer_state
FROM remove_duplicates