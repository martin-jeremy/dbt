select id, amount * 2 as amount2, date(ts) as d, flag from {{ ref('raw_types') }}
