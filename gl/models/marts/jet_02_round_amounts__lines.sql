-- JET 02 (lines): posting lines with a round amount above a minimum
select
    posting_line_id,
    journal_entry_id,
    posting_date,
    entered_at,
    posted_by,
    account_number,
    account_name,
    debit_credit,
    amount,
    description,
    is_anomaly,
    anomaly_type_code
from {{ ref('stg_gl__postings') }}
where
    {{ is_round_amount('amount', var('jet_02_round_multiple')) }}
    and amount >= {{ var('jet_02_lines_min_amount') }}
