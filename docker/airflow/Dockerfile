# Airflow com providers de OpenLineage, AWS e Spark para o pipeline medallion.
ARG AIRFLOW_VERSION=2.10.3
FROM apache/airflow:${AIRFLOW_VERSION}

# Providers: lineage (OpenLineage), AWS (boto/Glue/S3) e Spark Connect client
RUN pip install --no-cache-dir \
      apache-airflow-providers-openlineage \
      apache-airflow-providers-amazon \
      "pyspark[connect]==3.5.3"
