{% snapshot snap_check %}
{{ config(unique_key='id', strategy='check', check_cols=['status', 'note'], hard_deletes='invalidate') }}
select id, status, note from {{ source('src','manual_src') }}
{% endsnapshot %}
