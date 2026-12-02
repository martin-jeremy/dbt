{{ config(materialized=var('mat', 'view')) }}
select id, status from {{ source('src','manual_src') }}
