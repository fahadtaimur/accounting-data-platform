-- One row per user and account: how often each user posts to each account
with user_accounts as (
    select
        posted_by,
        account_number,
        count(distinct journal_entry_id) as user_account_entries
    from {{ ref('stg_gl__postings') }}
    group by posted_by, account_number
)

select
    posted_by,
    account_number,
    user_account_entries,
    -- share of this user's entries that go to this account
    cast(user_account_entries as double)
        / sum(user_account_entries) over (partition by posted_by) as share_of_user,
    -- share of this account's entries that come from this user
    cast(user_account_entries as double)
        / sum(user_account_entries) over (partition by account_number) as share_of_account
from user_accounts
