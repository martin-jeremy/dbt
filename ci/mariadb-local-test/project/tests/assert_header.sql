select * from {{ ref('m_header') }} where h is null or h <> 7
