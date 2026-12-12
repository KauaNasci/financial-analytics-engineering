
      update "postgres"."snapshots"."snap_ativos_status"
    set dbt_valid_to = DBT_INTERNAL_SOURCE.dbt_valid_to
    from "snap_ativos_status__dbt_tmp083831843906" as DBT_INTERNAL_SOURCE
    where DBT_INTERNAL_SOURCE.dbt_scd_id::text = "postgres"."snapshots"."snap_ativos_status".dbt_scd_id::text
      and DBT_INTERNAL_SOURCE.dbt_change_type::text in ('update'::text, 'delete'::text)
      
        and "postgres"."snapshots"."snap_ativos_status".dbt_valid_to is null;
      


    insert into "postgres"."snapshots"."snap_ativos_status" ("ativo_id", "regime_volatilidade", "ultima_cotacao", "data_cotacao", "dbt_updated_at", "dbt_valid_from", "dbt_valid_to", "dbt_scd_id")
    select DBT_INTERNAL_SOURCE."ativo_id",DBT_INTERNAL_SOURCE."regime_volatilidade",DBT_INTERNAL_SOURCE."ultima_cotacao",DBT_INTERNAL_SOURCE."data_cotacao",DBT_INTERNAL_SOURCE."dbt_updated_at",DBT_INTERNAL_SOURCE."dbt_valid_from",DBT_INTERNAL_SOURCE."dbt_valid_to",DBT_INTERNAL_SOURCE."dbt_scd_id"
    from "snap_ativos_status__dbt_tmp083831843906" as DBT_INTERNAL_SOURCE
    where DBT_INTERNAL_SOURCE.dbt_change_type::text = 'insert'::text;

  