
  create view "postgres"."public_staging"."stg_cotacoes__dbt_tmp"
    
    
      
  as (
    -- Camada staging: padroniza tipos e remove duplicidades caso o pipeline rode mais de uma vez no dia
with dados_brutos as (
    select * from "postgres"."raw"."cotacoes_ptax"
),

deduplicado as (
    select
        cast("dataHoraCotacao" as timestamp)::date as data_cotacao,
        cast("cotacaoCompra" as numeric(10,4)) as cotacao_compra,
        cast("cotacaoVenda" as numeric(10,4)) as cotacao_venda,
        cast(data_extracao as timestamp) as data_extracao,
        row_number() over (
            partition by cast("dataHoraCotacao" as timestamp)::date
            order by data_extracao desc
        ) as ordem_carga
    from dados_brutos
)

select
    data_cotacao,
    cotacao_compra,
    cotacao_venda,
    data_extracao
from deduplicado
where ordem_carga = 1
  );