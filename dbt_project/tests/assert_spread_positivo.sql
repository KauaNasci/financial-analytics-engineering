select *
from {{ ref('fct_cotacoes_diarias') }}
where cotacao_venda < cotacao_compra