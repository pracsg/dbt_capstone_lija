{% macro remove_duplicates(table_name, partition_col, order_col) %}

SELECT *
FROM {{ table_name }}

QUALIFY ROW_NUMBER() OVER (
    PARTITION BY {{ partition_col }}
    ORDER BY {{ order_col }} DESC
) = 1

{% endmacro %}