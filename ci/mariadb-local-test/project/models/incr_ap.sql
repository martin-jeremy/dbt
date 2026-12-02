{{ config(materialized='incremental', incremental_strategy='append') }}
select * from {{ source('src','manual_src') }}
{% if is_incremental() %} where updated_at > (select max(updated_at) from {{ this }}) {% endif %}
