# Pipeline End-to-End de Analytics Engineering: Monitoramento Cambial (USD/BRL)

Pipeline completo de engenharia analítica e inteligência de negócios para coleta, armazenamento em Data Lake, modelagem dimensional incremental, governança histórica (SCD Type 2) e visualização executiva da cotação diária do Dólar PTAX (Banco Central do Brasil).

## Arquitetura da Solução

```text
[API Banco Central (PTAX)] 
       │
       ▼ (Python + Requests + Pandas)
[Data Lake S3 - Parquet Particionado]  ──► (Camada Raw / Bronze)
       │
       ▼ (SQLAlchemy + Psycopg)
[PostgreSQL Cloud (Supabase)]
       │
       ▼ (dbt Core: Staging -> Intermediate -> Marts + Snapshots + Data Tests)
[Power BI Desktop]  ◄── (Consumo direto da camada Marts & Snapshots)
```

## Stack Tecnológica

* **Ingestão e Data Lake:** Python (`requests`, `pandas`, `pyarrow`), `boto3` (API compatível com AWS S3) salvando arquivos `.parquet` particionados por `ano/mes/dia`.
* **Data Warehouse:** PostgreSQL gerenciado em nuvem (Supabase).
* **Analytics Engineering (`dbt`):**
  * **Camada Staging (`stg_cotacoes`):** Deduplicação com `ROW_NUMBER()`, tipagem estrita e **Data Contract** (`contract: enforced: true`).
  * **Camada Intermediate (`int_cotacoes_metricas`):** Cálculo de fechamento anterior (`LAG`) e média móvel de 7 pregões (`AVG() OVER()`) via *Window Functions*.
  * **Camada Marts (`fct_cotacoes_diarias`):** Tabela fato **incremental** (`materialized='incremental'`, estratégia `delete+insert`) utilizando **Macro Jinja** para variação percentual diária.
  * **Governança Histórica (`snap_ativos_status`):** Implementação de **dbt Snapshot (SCD Type 2)** rastreando mudanças de regime (`Estável` vs. `Alta Volatilidade`).
  * **Qualidade de Dados:** Testes nativos (`unique`, `not_null`), pacote `dbt_expectations` e teste singular customizado (`assert_spread_positivo`).
* **CI/CD & Observabilidade:** GitHub Actions (agendamento diário) e publicação automatizada do `dbt docs` no GitHub Pages.
* **Visualização (BI):** Power BI Desktop com medidas DAX para monitoramento de tendência e auditoria histórica.

## Linhagem de Dados (dbt Lineage Graph)

![Linhagem dbt](docs/images/Linhagem.png)

## Dashboard Executivo (Power BI)

![Dashboard Power BI](docs/images/dashboard_preview.png)

## Como Executar Localmente

1. Clone o repositório e crie o ambiente virtual:
   ```bash
   git clone https://github.com/KauaNasci/financial-analytics-engineering.git
   cd financial-analytics-engineering
   python -m venv venv
   source venv/bin/activate  # Linux/Mac
   .\venv\Scripts\Activate.ps1 # Windows
   pip install -r requirements.txt
   ```
2. Configure um arquivo `.env` na raiz com as credenciais do Data Lake S3 e do PostgreSQL (`S3_ENDPOINT`, `S3_ACCESS_KEY`, `S3_SECRET_KEY`, `S3_REGION`, `S3_BUCKET`, `DB_HOST`, `DB_PASSWORD`, `DB_URI`).
3. Execute a ingestão e o pipeline `dbt`:
   ```bash
   python ingestion/extract_load.py
   cd dbt_project
   dbt deps
   dbt build --profiles-dir .
   ```
