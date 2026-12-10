import os
import io
from datetime import datetime, timedelta, timezone
import requests
import pandas as pd
import boto3
from sqlalchemy import create_engine, text
from dotenv import load_dotenv

load_dotenv()

def get_env_limpo(chave):
    valor = os.getenv(chave, "")
    return valor.strip()

def buscar_cotacoes_ptax(dias_retroativos=30):
    """Consulta a API OData do Banco Central para obter a cotacao diaria do Dolar PTAX."""
    hoje = datetime.now()
    data_fim = hoje.strftime("%m-%d-%Y")
    data_inicio = (hoje - timedelta(days=dias_retroativos)).strftime("%m-%d-%Y")

    dominio = "https://olinda." + "bcb.gov.br"
    rota = "/olinda/servico/PTAX/versao/v1/odata/CotacaoDolarPeriodo(dataInicial=@dataInicial,dataFinalCotacao=@dataFinalCotacao)"
    query = f"?@dataInicial='{data_inicio}'&@dataFinalCotacao='{data_fim}'&`$format=json"

    resposta = requests.get(dominio + rota + query, timeout=30)
    resposta.raise_for_status()

    registros = resposta.json().get("value", [])
    df = pd.DataFrame(registros)

    if not df.empty:
        df["data_extracao"] = datetime.now(timezone.utc).replace(tzinfo=None)

    return df

def enviar_para_datalake(df):
    """Salva os dados brutos em formato Parquet particionado por data no bucket S3."""
    cliente_s3 = boto3.client(
        "s3",
        endpoint_url=get_env_limpo("S3_ENDPOINT"),
        aws_access_key_id=get_env_limpo("S3_ACCESS_KEY"),
        aws_secret_access_key=get_env_limpo("S3_SECRET_KEY"),
        region_name=get_env_limpo("S3_REGION"),
    )

    agora = datetime.now()
    chave_arquivo = f"raw/bcb_ptax/ano={agora.year}/mes={agora.month:02d}/dia={agora.day:02d}/ptax.parquet"

    buffer = io.BytesIO()
    df.to_parquet(buffer, index=False)
    buffer.seek(0)

    cliente_s3.put_object(
        Bucket=get_env_limpo("S3_BUCKET"),
        Key=chave_arquivo,
        Body=buffer.getvalue(),
    )
    print(f"[S3] Arquivo salvo com sucesso: {chave_arquivo}")

def carregar_camada_raw(df):
    """Insere os dados coletados na tabela raw do PostgreSQL para processamento incremental."""
    engine = create_engine(get_env_limpo("DB_URI"))
    with engine.begin() as conexao:
        conexao.execute(text("CREATE SCHEMA IF NOT EXISTS raw;"))
        df.to_sql("cotacoes_ptax", conexao, schema="raw", if_exists="append", index=False)
    print(f"[Postgres] {len(df)} linhas inseridas em raw.cotacoes_ptax")

if __name__ == "__main__":
    df_cotacoes = buscar_cotacoes_ptax()
    if df_cotacoes.empty:
        print("Nenhuma cotacao retornada pela API do BCB para o periodo.")
    else:
        enviar_para_datalake(df_cotacoes)
        carregar_camada_raw(df_cotacoes)
