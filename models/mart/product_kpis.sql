WITH sales AS (
    SELECT
        order_key,
        product_key,
        quantity,
        sales_amount
    FROM {{ ref('fct_sales') }}
    WHERE order_status = 'Completed'
),

products AS (
    SELECT
        product_key,
        product_name,
        product_category
    FROM {{ ref('dim_product') }}
),

orders AS (
    SELECT
        order_key,
        date_key
    FROM {{ ref('fct_order') }}
),

product_sales AS (
    SELECT
        p.product_name,
        p.product_category,
        SUM(s.quantity) AS total_quantity_sold,
        SUM(s.sales_amount) AS product_revenue

    FROM sales s

    LEFT JOIN products p
        ON s.product_key = p.product_key

    GROUP BY
        p.product_name,
        p.product_category
),

best_selling_product AS (
    SELECT
        product_name,
        total_quantity_sold
    FROM product_sales
    ORDER BY total_quantity_sold DESC
    LIMIT 1
),

category_monthly_revenue AS (
    SELECT
        p.product_category,
        DATE_TRUNC('MONTH', o.date_key)::DATE AS revenue_month,
        SUM(s.sales_amount) AS category_revenue

    FROM sales s

    LEFT JOIN products p
        ON s.product_key = p.product_key

    LEFT JOIN orders o
        ON s.order_key = o.order_key

    GROUP BY
        p.product_category,
        DATE_TRUNC('MONTH', o.date_key)::DATE
),

category_growth AS (
    SELECT
        product_category,
        revenue_month,
        category_revenue,

        LAG(category_revenue) OVER (
            PARTITION BY product_category
            ORDER BY revenue_month
        ) AS previous_month_revenue

    FROM category_monthly_revenue
),

final AS (
    SELECT
        cg.product_category,
        cg.revenue_month,
        cg.category_revenue,

        ROUND(
            (cg.category_revenue - cg.previous_month_revenue)
            * 100.0 /
            NULLIF(cg.previous_month_revenue, 0),
            2
        ) AS category_growth_percentage,

        bsp.product_name AS best_selling_product,
        bsp.total_quantity_sold AS best_selling_quantity

    FROM category_growth cg

    CROSS JOIN best_selling_product bsp
)

SELECT *
FROM final