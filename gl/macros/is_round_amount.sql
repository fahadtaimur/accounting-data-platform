-- Macro to test round amounts
{% macro is_round_amount(column, multiple) %}
    mod({{ column }}, {{ multiple }}) = 0
{% endmacro %}
