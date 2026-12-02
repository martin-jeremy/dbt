{% snapshot snap_vtc %}
{{ config(unique_key='id', strategy='timestamp', updated_at='updated_at', dbt_valid_to_current="cast('9999-12-31' as datetime)") }}
select id, status, updated_at from {{ source('src','manual_src') }}
{% endsnapshot %}
