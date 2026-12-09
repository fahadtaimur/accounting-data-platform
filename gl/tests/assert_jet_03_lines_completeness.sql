-- Independent check that every line with no cents above the minimum
-- threshold is captured in JET 03
select
    p.posting_line_id
from {{ ref('stg_gl__postings') }} as p
left join {{ ref('jet_03_whole_amounts__lines') }} as wl
    on p.posting_line_id = wl.posting_line_id
where {{ is_round_amount('p.amount', var('jet_03_whole_multiple')) }}
    and p.amount >= {{ var('jet_03_lines_min_amount') }}
    and wl.posting_line_id is null
