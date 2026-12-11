{% snapshot snap_customers %}

{{
    config(
        target_schema='SNAPSHOTS',
        unique_key='customer_id',
        strategy='check',
        check_cols=[
            'customer_city',
            'customer_state',
            'customer_email'
        ]
    )
}}

SELECT
    customer_id,
    customer_first_name,
    customer_last_name,
    customer_email,
    signup_date,
    customer_city,
    customer_state

FROM {{ ref('stg_customers') }}

{% endsnapshot %}