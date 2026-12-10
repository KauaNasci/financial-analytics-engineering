



select
    'USD_BRL' as ativo_id,
    regime_volatilidade,
    cotacao_venda as ultima_cotacao,
    data_cotacao
from "postgres"."public_marts"."fct_cotacoes_diarias"
order by data_cotacao desc
limit 1
