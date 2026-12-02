{{ config(materialized='incremental', incremental_strategy='delete+insert', unique_key='id', on_schema_change='fail') }}
select 1 as id, 'v1' as val
{% if is_incremental() %} union all select 2, 'v2' {% endif %}
