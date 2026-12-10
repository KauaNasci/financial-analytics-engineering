
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  select *
from "postgres"."public_marts"."fct_cotacoes_diarias"
where cotacao_venda < cotacao_compra
  
  
      
    ) dbt_internal_test