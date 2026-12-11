SELECT
    customer_id AS customer_key,
    customer_first_name,
    customer_last_name,
    CONCAT(
        customer_first_name,
        ' ',
        customer_last_name
    ) AS customer_name,
    customer_email,
    signup_date,
    customer_city,
    customer_state

FROM {{ ref('stg_customers') }}