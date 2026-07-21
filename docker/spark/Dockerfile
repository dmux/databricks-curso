# Spark 3.5.x (Scala 2.12) com Delta, conector Unity Catalog, hadoop-aws e OpenLineage.
ARG SPARK_VERSION=3.5.3
FROM apache/spark:${SPARK_VERSION}

USER root

# Versões dos conectores (Scala 2.12 — compatível com a imagem oficial)
# SPARK_VERSION precisa ser redeclarado após o FROM para uso nas instruções abaixo
ARG SPARK_VERSION=3.5.3
ARG DELTA_VERSION=3.2.1
ARG UC_SPARK_CONNECTOR=0.2.1
ARG HADOOP_AWS_VERSION=3.3.4
ARG AWS_SDK_BUNDLE_VERSION=1.12.262
ARG OPENLINEAGE_VERSION=1.34.0

ENV SPARK_HOME=/opt/spark
ENV PATH=$SPARK_HOME/bin:$PATH

# Lista de pacotes Maven (resolvida com dependências transitivas).
# spark-connect não está no assembly da imagem oficial; incluímos p/ o Connect server.
ENV SPARK_PACKAGES="org.apache.spark:spark-connect_2.12:${SPARK_VERSION},org.apache.spark:spark-hadoop-cloud_2.12:${SPARK_VERSION},io.delta:delta-spark_2.12:${DELTA_VERSION},io.unitycatalog:unitycatalog-spark_2.12:${UC_SPARK_CONNECTOR},org.apache.hadoop:hadoop-aws:${HADOOP_AWS_VERSION},com.amazonaws:aws-java-sdk-bundle:${AWS_SDK_BUNDLE_VERSION},io.openlineage:openlineage-spark_2.12:${OPENLINEAGE_VERSION}"

# Pré-baixa os jars para o cache Ivy da imagem (runtime fica offline e rápido)
RUN apt-get update && apt-get install -y --no-install-recommends curl \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /opt/spark/.ivy2 \
    && echo ":quit" | $SPARK_HOME/bin/spark-shell --packages "$SPARK_PACKAGES" \
       --conf spark.jars.ivy=/opt/spark/.ivy2 >/tmp/prefetch.log 2>&1 || cat /tmp/prefetch.log

COPY entrypoint.sh /opt/entrypoint.sh
# Cache Ivy e entrypoint precisam ser acessíveis/graváveis pelo usuário spark (uid 185)
RUN chmod +x /opt/entrypoint.sh && chown -R 185:0 /opt/spark/.ivy2

USER spark
ENTRYPOINT ["/opt/entrypoint.sh"]
