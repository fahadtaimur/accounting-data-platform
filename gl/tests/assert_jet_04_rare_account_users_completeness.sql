-- Checks that every line on an account the user rarely uses is captured in JET 04.
select
    p.posting_line_id
from {{ ref('stg_gl__postings') }} as p
inner join {{ ref('int_user_account_activity') }} as ia
    on p.posted_by = ia.posted_by
    and p.account_number = ia.account_number
left join {{ ref('jet_04_rare_account_users') }} as ra
    on p.posting_line_id = ra.posting_line_id
where
    ia.share_of_user <= {{ var('jet_04_max_share_of_user') }}
    and ra.posting_line_id is null
