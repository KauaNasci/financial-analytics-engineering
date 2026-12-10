
    
    

select
    data_cotacao as unique_field,
    count(*) as n_records

from "postgres"."public_staging"."stg_cotacoes"
where data_cotacao is not null
group by data_cotacao
having count(*) > 1


