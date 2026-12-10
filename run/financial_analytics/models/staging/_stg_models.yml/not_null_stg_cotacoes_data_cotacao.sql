
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select data_cotacao
from "postgres"."public_staging"."stg_cotacoes"
where data_cotacao is null



  
  
      
    ) dbt_internal_test