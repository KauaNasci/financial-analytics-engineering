
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select cotacao_compra
from "postgres"."public_staging"."stg_cotacoes"
where cotacao_compra is null



  
  
      
    ) dbt_internal_test