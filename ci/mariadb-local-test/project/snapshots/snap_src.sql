{% snapshot snap_src %}
{{ config(unique_key='id', strategy='timestamp', updated_at='updated_at') }}
select * from {{ source('src','manual_src') }}
{% endsnapshot %}
