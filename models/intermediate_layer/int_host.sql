{{
    config(
    materialized='incremental',
    unique_key ='host_id',
    incremental_strategy='merge',
    on_schema_change='sync_all_columns'
)}}

select host_id,
       host_name,
       created_at ,
       FLAG
  from {{ref('hosts')}}
{% if is_incremental() %}
 where created_at > (SELECT DATEADD(
        DAY,
        -3,( SELECT COALESCE(MAX(created_at),'1900-01-01'::TIMESTAMP)
    FROM {{ this }}
)
)
)
{% endif %}
order by host_id