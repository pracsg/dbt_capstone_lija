WITH orders AS (
    SELECT
        order_id,
        customer_id
    FROM {{ ref('stg_orders') }}
),

order_items AS (
    SELECT
        order_id,
        product_id,
        order_quantity,
        item_unit_price
    FROM {{ ref('stg_order_items') }}
),

customers AS (
    SELECT
        customer_id,
        customer_first_name,
        customer_last_name
    FROM {{ ref('stg_customers') }}
),

products AS (
    SELECT
        product_id,
        product_category
    FROM {{ ref('stg_products') }}
),

final AS (
    SELECT
        o.order_id,

        SUM(oi.item_unit_price * oi.order_quantity)
            AS order_amount,

        CONCAT(
            c.customer_first_name,
            ' ',
            c.customer_last_name
        ) AS customer_name,

        p.product_category

    FROM orders o

    LEFT JOIN order_items oi
        ON o.order_id = oi.order_id

    LEFT JOIN customers c
        ON o.customer_id = c.customer_id

    LEFT JOIN products p
        ON oi.product_id = p.product_id

    GROUP BY
        o.order_id,
        c.customer_id,
        c.customer_first_name,
        c.customer_last_name,
        p.product_category
)

SELECT
    order_id,
    order_amount,
    customer_name,
    product_category
FROM final