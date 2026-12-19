-- JET 05 (lines): postings whose description contains one or more keywords
with keywords as (
    select
        keyword,
        category
    from {{ ref('jet_keyword_list') }}
),
postings as (
    select * from {{ ref('stg_gl__postings') }}
),
descriptions as (
    select distinct description
    from postings
),
-- detect keywords on distinct descriptions
description_keywords as (
    select
        d.description,
        {{ dbt.listagg('k.keyword', "', '", 'order by k.keyword') }} as keywords,
        count(*) as keyword_count,
        count(distinct k.category) as category_count
    from descriptions as d
    inner join keywords as k
        on regexp_extract(lower(d.description), '\b' || k.keyword || '\b') <> ''
    group by d.description
)
select
    p.posting_line_id,
    p.journal_entry_id,
    p.posting_date,
    p.entered_at,
    p.posted_by,
    p.account_number,
    p.account_name,
    p.debit_credit,
    p.amount,
    p.description,
    dk.keywords,
    dk.keyword_count,
    dk.category_count,
    p.is_anomaly,
    p.anomaly_type_code
from postings as p
inner join description_keywords as dk
    on p.description = dk.description
