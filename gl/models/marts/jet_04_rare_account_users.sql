-- JET 04 (lines): postings to an account the user rarely uses
with postings as (
    select * from {{ ref('stg_gl__postings') }}
),
user_account_activity as (
    select * from {{ ref('int_user_account_activity') }}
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
    a.user_account_entries,
    a.share_of_user,
    a.share_of_account,
    p.is_anomaly,
    p.anomaly_type_code
from postings as p
inner join user_account_activity as a
    on p.posted_by = a.posted_by
    and p.account_number = a.account_number
where a.share_of_user <= {{ var('jet_04_max_share_of_user') }}
