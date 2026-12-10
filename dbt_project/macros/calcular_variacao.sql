{% macro calcular_variacao_percentual(valor_atual, valor_anterior) %}
    ROUND(
        ((( {{ valor_atual }} - {{ valor_anterior }} ) / NULLIF({{ valor_anterior }}, 0)) * 100)::numeric,
        4
    )
{% endmacro %}
