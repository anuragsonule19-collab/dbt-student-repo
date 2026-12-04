{{
    config(
    materialized='incremental',
    unique_key ='listing_id' ,
    incremental_strategy='merge'
)}}

select listing_id,
       host_id,
       property_type,
       room_type,
       city,
       country,
       created_at 
  from {{ref('listings')}}
{% if is_incremental() %}
 where created_at > (SELECT DATEADD(
        DAY,
        -3,( SELECT COALESCE(MAX(created_at),'1900-01-01'::TIMESTAMP)
    FROM {{ this }}
)
)
)
{% endif %}
order by listing_id