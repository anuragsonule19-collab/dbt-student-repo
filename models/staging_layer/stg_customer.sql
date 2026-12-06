SELECT
    CUSTOMER_ID,
    CUSTOMER_NAME,
    EMAIL,
    LOAD_TIMESTAMP
FROM {{ source('staging_layer', 'RAW_CUSTOMER') }}
