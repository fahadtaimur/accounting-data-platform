{% test is_round_amount(model, column_name, multiple) %}
-- Fail on any row where the column is not a multiple of 'multiple'
select
    *
from {{ model }}
where not ({{ is_round_amount(column_name, multiple) }})
{% endtest %}
