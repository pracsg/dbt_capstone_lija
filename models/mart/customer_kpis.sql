WITH customers AS (
    SELECT
        customer_key,
        customer_name
    FROM {{ ref('dim_customers') }}
),

orders AS (
    SELECT
        order_key,
        customer_key,
        order_amount,
        order_status
    FROM {{ ref('fct_order') }}
),

customer_metrics AS (
    SELECT
        c.customer_key,
        c.customer_name,

        COUNT(
            CASE
                WHEN o.order_status = 'Completed'
                THEN o.order_key
            END
        ) AS total_orders,

        COALESCE(
            SUM(
                CASE
                    WHEN o.order_status = 'Completed'
                    THEN o.order_amount
                    ELSE 0
                END
            ), 0
        ) AS customer_lifetime_value

    FROM customers c

    LEFT JOIN orders o
        ON c.customer_key = o.customer_key

    GROUP BY
        c.customer_key,
        c.customer_name
),

final AS (
    SELECT
        COUNT(*) AS total_customers,

        COUNT(
            CASE
                WHEN total_orders >= 1 THEN 1
            END
        ) AS active_customers,

        COUNT(
            CASE
                WHEN total_customers > 1
                THEN 1
            END
        ) AS repeat_customers,

        SUM(customer_lifetime_value)
            AS customer_lifetime_value

    FROM customer_metrics
)

SELECT
    total_customers,
    active_customers,
    repeat_customers,
    customer_lifetime_value
FROM final