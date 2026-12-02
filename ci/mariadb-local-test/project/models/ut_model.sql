select id, upper(status) as status_u from {{ source('src','manual_src') }} where status is not null
