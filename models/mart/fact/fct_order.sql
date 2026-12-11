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
        order_id,
        order_quantity,
        item_unit_price

    FROM {{ ref('stg_order_items') }}
),

final AS (
    SELECT
        o.order_id AS order_key,
        o.customer_id AS customer_key,
        o.order_date AS date_key,
        o.order_status,

        COALESCE(
            SUM(oi.order_quantity * oi.item_unit_price),
            0
        ) AS order_amount

    FROM orders o

    LEFT JOIN order_items oi
        ON o.order_id = oi.order_id

    GROUP BY
        o.order_id,
        o.customer_id,
        o.order_date,
        o.order_status
)

SELECT *
FROM final