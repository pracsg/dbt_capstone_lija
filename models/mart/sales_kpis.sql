WITH orders AS (
    SELECT
        order_key,
        date_key,
        order_amount
    FROM {{ ref('fct_order') }}
    WHERE order_status = 'Completed'
),

sales AS (
    SELECT
        order_key,
        product_key,
        sales_amount
    FROM {{ ref('fct_sales') }}
    WHERE order_status = 'Completed'
),

products AS (
    SELECT
        product_key,
        product_name
    FROM {{ ref('dim_product') }}
),

final AS (
    SELECT
        DATE_TRUNC('MONTH', o.date_key)::DATE AS revenue_month,
        p.product_name,

        SUM(s.sales_amount) AS product_revenue,

        SUM(SUM(s.sales_amount))
            OVER (PARTITION BY DATE_TRUNC('MONTH', o.date_key))
            AS monthly_revenue,

        SUM(SUM(s.sales_amount))
            OVER () AS total_revenue,

        SUM(SUM(s.sales_amount))
            OVER () /
        NULLIF(
            (SELECT COUNT(*) FROM orders), 0
        ) AS avg_order_value

    FROM orders o

    LEFT JOIN sales s
        ON o.order_key = s.order_key

    LEFT JOIN products p
        ON s.product_key = p.product_key

    GROUP BY
        DATE_TRUNC('MONTH', o.date_key)::DATE,
        p.product_name
)

SELECT *
FROM final