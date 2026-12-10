{% snapshot snap_ativos_status %}

{{
    config(
      target_schema='snapshots',
      unique_key='ativo_id',
      strategy='check',
      check_cols=['regime_volatilidade'],
    )
}}

select
    'USD_BRL' as ativo_id,
    regime_volatilidade,
    cotacao_venda as ultima_cotacao,
    data_cotacao
from {{ ref('fct_cotacoes_diarias') }}
order by data_cotacao desc
limit 1

{% endsnapshot %}