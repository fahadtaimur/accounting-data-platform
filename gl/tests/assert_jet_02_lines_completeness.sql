-- Independent check to verify that all line amounts that are round numbers
-- and above the minimum threshold are captured
select p.posting_line_id
from {{ ref('stg_gl__postings') }} as p
left join {{ ref('jet_02_round_amounts__lines') }} as rl
    on p.posting_line_id = rl.posting_line_id
where {{ is_round_amount('p.amount', var('jet_02_round_multiple')) }}
    and p.amount >= {{ var('jet_02_lines_min_amount') }}
    and rl.posting_line_id is null
