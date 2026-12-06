{{config(
    materialized = 'ephemeral'
)}}

select * from {{source('staging_layer','employees')}}