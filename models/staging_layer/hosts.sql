 with
 host as (
          select * from (select host_id,
                 host_name,
                 created_at,
           row_number() over (partition by host_id order by created_at desc) as rn
          from {{source('staging_layer','hosts')}}
 )
 where rn = 1 
 )

select host_id,
       host_name,
       created_at
 from host
order by host_id