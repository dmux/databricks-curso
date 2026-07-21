"""
Pipeline Medallion (bronze -> silver -> gold) orquestrado pelo Airflow.

Cada task conecta ao Spark Connect server (sc://spark-connect:15002) e executa
uma etapa da transformação, gravando tabelas Delta no data lake S3 (Ministack).
O Spark Connect server já tem o listener OpenLineage ativo, então a linhagem
aparece automaticamente no Marquez. Equivalente a um "Databricks Workflow".
"""
from __future__ import annotations

from datetime import datetime

from airflow.decorators import dag, task

SPARK_CONNECT_URL = "sc://spark-connect:15002"


def _spark():
    from pyspark.sql import SparkSession
    return SparkSession.builder.remote(SPARK_CONNECT_URL).getOrCreate()


@dag(
    dag_id="medallion_pipeline",
    schedule=None,               # disparo manual no curso (pode virar @daily)
    start_date=datetime(2024, 1, 1),
    catchup=False,
    tags=["curso", "medallion", "delta"],
)
def medallion_pipeline():

    @task
    def bronze():
        spark = _spark()
        (spark.read.option("header", True).option("inferSchema", True)
             .csv("/opt/data/vendas.csv")
             .write.format("delta").mode("overwrite")
             .save("s3a://bronze/vendas"))
        (spark.read.option("header", True).option("inferSchema", True)
             .csv("/opt/data/clientes.csv")
             .write.format("delta").mode("overwrite")
             .save("s3a://bronze/clientes"))

    @task
    def silver():
        spark = _spark()
        vendas = spark.read.format("delta").load("s3a://bronze/vendas")
        clientes = spark.read.format("delta").load("s3a://bronze/clientes")
        enriquecido = (
            vendas.dropDuplicates(["venda_id"])
                  .withColumn("valor_total",
                              (vendas.quantidade * vendas.preco_unitario))
                  .join(clientes, on="cliente_id", how="left")
        )
        (enriquecido.write.format("delta").mode("overwrite")
                    .save("s3a://silver/vendas"))

    @task
    def gold():
        spark = _spark()
        df = spark.read.format("delta").load("s3a://silver/vendas")
        df.createOrReplaceTempView("v")
        faturamento = spark.sql(
            "SELECT cidade, produto, SUM(valor_total) AS faturamento, "
            "COUNT(*) AS pedidos FROM v GROUP BY cidade, produto"
        )
        (faturamento.write.format("delta").mode("overwrite")
                    .save("s3a://gold/faturamento"))

    bronze() >> silver() >> gold()


medallion_pipeline()
