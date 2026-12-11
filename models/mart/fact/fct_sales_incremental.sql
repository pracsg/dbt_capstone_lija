{{ config(
    materialized='incremental',
    unique_key='sales_key'
) }}

WITH sales AS (
    SELECT
        sales_key,
        order_key,
        customer_key,
        product_key,
        date_key,
        quantity,
        unit_price,
        sales_amount,
        order_status
    FROM {{ ref('fct_sales') }}
),

final AS (
    SELECT
        sales_key,
        order_key,
        customer_key,
        product_key,
        date_key AS order_date,
        quantity,
        unit_price,
        sales_amount,
        order_status
    FROM sales

    {% if is_incremental() %}

    WHERE date_key > (
        SELECT MAX(order_date)
        FROM {{ this }}
    )

    {% endif %}
)

SELECT *
FROM final