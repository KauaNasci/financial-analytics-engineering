{{
    config(
        materialized='incremental',
        unique_key='data_cotacao',
        incremental_strategy='delete+insert'
    )
}}

-- Tabela fato incremental: reprocessa apenas a janela mais recente e classifica o regime de volatilidade
with metricas as (
    select
        data_cotacao,
        cotacao_compra,
        cotacao_venda,
        media_movel_7d,
        {{ calcular_variacao_percentual('cotacao_venda', 'cotacao_anterior') }} as variacao_diaria_pct,
        case
            when abs({{ calcular_variacao_percentual('cotacao_venda', 'cotacao_anterior') }}) >= 1.0 then 'Alta Volatilidade'
            else 'Estavel'
        end as regime_volatilidade,
        data_extracao
    from {{ ref('int_cotacoes_metricas') }}
)

select * from metricas

{% if is_incremental() %}
  where data_cotacao >= (select max(data_cotacao) from {{ this }})
{% endif %}