

-- Tabela fato incremental: reprocessa apenas a janela mais recente e classifica o regime de volatilidade
with metricas as (
    select
        data_cotacao,
        cotacao_compra,
        cotacao_venda,
        media_movel_7d,
        
    ROUND(
        ((( cotacao_venda - cotacao_anterior ) / NULLIF(cotacao_anterior, 0)) * 100)::numeric,
        4
    )
 as variacao_diaria_pct,
        case
            when abs(
    ROUND(
        ((( cotacao_venda - cotacao_anterior ) / NULLIF(cotacao_anterior, 0)) * 100)::numeric,
        4
    )
) >= 1.0 then 'Alta Volatilidade'
            else 'Estavel'
        end as regime_volatilidade,
        data_extracao
    from "postgres"."public_intermediate"."int_cotacoes_metricas"
)

select * from metricas


  where data_cotacao >= (select max(data_cotacao) from "postgres"."public_marts"."fct_cotacoes_diarias")
