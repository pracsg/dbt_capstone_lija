SELECT
    product_id AS product_key,
    product_name,
    product_category,
    product_price

FROM {{ ref('stg_products') }}