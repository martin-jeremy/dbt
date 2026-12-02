{{ config(materialized='table', sql_header="set @dbt_header_test = 7;") }}
select @dbt_header_test as h
