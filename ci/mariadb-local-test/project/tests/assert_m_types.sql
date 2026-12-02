-- returns rows when a util macro gives the wrong answer
select * from {{ ref('m_types') }}
where not (
  bad_int is null and good_int = 42
  and dd_month = 1 and dd_day = 1 and dd_year = 1
  and sp_out = '' and sp_neg_out = '' and sp_last = 'c'
  and id_str = cast(id as char)
)
