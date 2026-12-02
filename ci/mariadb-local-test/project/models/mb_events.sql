{{ config(materialized='incremental', incremental_strategy='microbatch', event_time='updated_at', begin='2024-01-01', batch_size='day', lookback=1) }}
select id, status, updated_at from {{ source('src','manual_src') }}
