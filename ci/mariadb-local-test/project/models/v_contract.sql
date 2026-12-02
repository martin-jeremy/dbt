{{ config(materialized='view') }}
select id, status from {{ source('src','manual_src') }}
