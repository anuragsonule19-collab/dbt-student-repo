with
int_host as (
    select * from {{ref('int_host')}}
),

int_listing as (
    select * from {{ref('int_listing')}}
),

booking as (
    select * from {{ref('booking')}}
),

final as(
    select host.host_id,
           host.host_name,
           listing.city,
           listing.country,
           listing.property_type,
           listing.room_type,
           cast(booking.booking_date as date) as booking_date,
           booking.booking_amount
           
       from int_host as host 
       join int_listing as listing
       on host.host_id = listing.host_id
       join booking  
       on listing.listing_id = booking.listing_id
)

select * from final 
order by host_id