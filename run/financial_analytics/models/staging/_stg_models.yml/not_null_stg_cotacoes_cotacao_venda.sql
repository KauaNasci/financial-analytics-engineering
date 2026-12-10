
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select cotacao_venda
from "postgres"."public_staging"."stg_cotacoes"
where cotacao_venda is null



  
  
      
    ) dbt_internal_test