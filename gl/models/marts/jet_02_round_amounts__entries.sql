select
    journal_entry_id,
    posting_date,
    entered_at,
    posted_by,
    line_count,
    cast(debit_total as decimal(18, 2)) as amount,
    is_anomaly,
    anomaly_type_code
from {{ ref('int_journal_entry_headers') }}
where
    {{ is_round_amount('debit_total', var('jet_02_round_multiple')) }}
    and debit_total >= {{ var('jet_02_entries_min_amount') }}
