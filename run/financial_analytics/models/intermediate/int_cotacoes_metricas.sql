
  create view "postgres"."public_intermediate"."int_cotacoes_metricas__dbt_tmp"
    
    
  as (
    -- Camada intermediate: calcula fechamento anterior e media movel de 7 pregoes usando Window Functions
with base_staging as (
    select * from "postgres"."public_staging"."stg_cotacoes"
),

calculo_indicadores as (
    select
        data_cotacao,
        cotacao_compra,
        cotacao_venda,
        lag(cotacao_venda) over (order by data_cotacao) as cotacao_anterior,
        round(
            avg(cotacao_venda) over (
                order by data_cotacao
                rows between 6 preceding and current row
            ), 4
        ) as media_movel_7d,
        data_extracao
    from base_staging
)

select * from calculo_indicadores
  );