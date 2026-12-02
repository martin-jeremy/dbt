{% snapshot snap_newrec %}
{{ config(unique_key='id', strategy='timestamp', updated_at='updated_at', hard_deletes='new_record') }}
select id, status, updated_at from {{ source('src','manual_src') }}
{% endsnapshot %}
