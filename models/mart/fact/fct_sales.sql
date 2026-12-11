WITH orders AS (
    SELECT
        order_id,
        customer_id,
        order_date,
        order_status

    FROM {{ ref('stg_orders') }}
),

order_items AS (
    SELECT
        order_item_id,
        order_id,
        product_id,
        order_quantity,
        item_unit_price

    FROM {{ ref('stg_order_items') }}
),

final AS (
    SELECT
        oi.order_item_id AS sales_key,
        o.order_id AS order_key,
        o.customer_id AS customer_key,
        oi.product_id AS product_key,
        o.order_date AS date_key,

        oi.order_quantity AS quantity,
        oi.item_unit_price AS unit_price,

        (oi.order_quantity * oi.item_unit_price)
            AS sales_amount,

        o.order_status

    FROM order_items oi

    INNER JOIN orders o
        ON oi.order_id = o.order_id
)

SELECT *
FROM final