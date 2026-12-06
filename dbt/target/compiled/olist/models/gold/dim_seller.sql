-- Gold: one row per seller, with location coordinates.
select
    s.seller_id,
    s.city,
    s.state,
    s.zip_prefix,
    g.latitude,
    g.longitude
from "neondb"."silver"."stg_sellers" s
left join "neondb"."silver"."stg_geolocation" g on g.zip_prefix = s.zip_prefix