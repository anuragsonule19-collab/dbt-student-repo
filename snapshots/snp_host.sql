
{% snapshot snp_host %}

{{
    config(
        target_schema='SNAPSHOTS',
        unique_key='host_id',
        strategy='check',
        check_cols=['host_name']
    )
}}

SELECT *
FROM {{ ref('hosts') }}

{% endsnapshot %}
