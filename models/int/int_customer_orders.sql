WITH orders AS (
    SELECT
        order_id,
        customer_id
    FROM {{ ref('stg_orders') }}
),

order_items AS (
    SELECT
        order_id,
        order_quantity,
        item_unit_price
    FROM {{ ref('stg_order_items') }}
),

order_totals AS (
    SELECT
        o.customer_id,
        o.order_id,
        SUM(oi.order_quantity * oi.item_unit_price) AS order_amount

    FROM orders o

    LEFT JOIN order_items oi
        ON o.order_id = oi.order_id

    GROUP BY
        o.customer_id,
        o.order_id
),

final AS (
    SELECT
        customer_id,
        COUNT(DISTINCT order_id) AS total_orders,
        COALESCE(SUM(order_amount), 0) AS total_spent,
        COALESCE(AVG(order_amount), 0) AS avg_order_value

    FROM order_totals

    GROUP BY customer_id
)

SELECT
    customer_id,
    total_orders,
    total_spent,
    avg_order_value
FROM final