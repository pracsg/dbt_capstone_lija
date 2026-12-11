WITH product_source_data AS (
    SELECT
        CAST(product_id AS INT) AS product_id,
        TRIM(product_name) AS product_name,
        UPPER(TRIM(category)) AS product_category,
        CAST(price AS DECIMAL(10,2)) AS product_price
    FROM {{ source('raw_stg_src', 'products') }}
),

remove_duplicates AS (
   {{ remove_duplicates('product_source_data', 'product_id', 'product_id') }}
)

SELECT
    product_id,
    product_name,
    product_category,
    product_price
FROM remove_duplicates