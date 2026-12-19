-- Keywords must be entered as lowercase
select keyword
from {{ ref('jet_keyword_list') }}
where keyword <> lower(keyword)
