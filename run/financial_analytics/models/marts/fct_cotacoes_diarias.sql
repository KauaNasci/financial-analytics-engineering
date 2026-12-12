
      
        
        
        delete from "postgres"."public_marts"."fct_cotacoes_diarias" as DBT_INTERNAL_DEST
        where (data_cotacao) in (
            select distinct data_cotacao
            from "fct_cotacoes_diarias__dbt_tmp083826081213" as DBT_INTERNAL_SOURCE
        );

    

    insert into "postgres"."public_marts"."fct_cotacoes_diarias" ("data_cotacao", "cotacao_compra", "cotacao_venda", "media_movel_7d", "variacao_diaria_pct", "regime_volatilidade", "data_extracao")
    (
        select "data_cotacao", "cotacao_compra", "cotacao_venda", "media_movel_7d", "variacao_diaria_pct", "regime_volatilidade", "data_extracao"
        from "fct_cotacoes_diarias__dbt_tmp083826081213"
    )
  