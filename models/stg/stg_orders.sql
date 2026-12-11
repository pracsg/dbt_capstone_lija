
WITH order_source_data AS (
SELECT
    order_id,
    customer_id,
    CAST(order_date AS DATE) AS order_date,
    UPPER(status) AS order_status,
FROM {{ source('raw_stg_src', 'orders') }} ),

remove_duplicates AS (
   {{ remove_duplicates('order_source_data', 'order_id', 'order_date') }}
)

SELECT
    order_id,
    customer_id,
    order_date,
FROM remove_duplicates