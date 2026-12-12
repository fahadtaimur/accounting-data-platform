-- int_user_account_activity should have one row per user and account.
-- Returns any user/account pair that appears more than once.
select
    posted_by,
    account_number,
    count(*) as row_count
from {{ ref('int_user_account_activity') }}
group by posted_by, account_number
having count(*) > 1
