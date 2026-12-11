WITH payment_source_data AS (
SELECT
    payment_id,
    order_id,
    payment_method,
    amount,
    CAST(payment_date AS DATE) AS payment_date,
FROM {{ source('raw_stg_src', 'payments') }}
),

remove_duplicates AS (
   {{ remove_duplicates('payment_source_data', 'payment_id', 'payment_date') }}
)

SELECT 
    payment_id,
    order_id,
    payment_method,
    amount,
    payment_date
FROM remove_duplicates