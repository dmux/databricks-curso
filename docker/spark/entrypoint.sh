#!/bin/bash
# ============================================================================
# Entrypoint multi-modo do Spark. SPARK_MODE define o papel do container:
#   master  -> Spark standalone master (UI 8080, RPC 7077)
#   worker  -> Spark worker ligado ao master
#   connect -> Spark Connect server (gRPC 15002) com Delta + UC + s3a + OL
# ============================================================================
set -e

SPARK_HOME="${SPARK_HOME:-/opt/spark}"
MODE="${SPARK_MODE:-connect}"

# Reconstrói a lista de pacotes a partir das versões do ambiente (.env)
PKGS="org.apache.spark:spark-hadoop-cloud_2.12:${SPARK_VERSION:-3.5.3}"
PKGS="${PKGS},io.delta:delta-spark_2.12:${DELTA_VERSION:-3.2.1}"
PKGS="${PKGS},io.unitycatalog:unitycatalog-spark_2.12:${UC_SPARK_CONNECTOR:-0.2.1}"
PKGS="${PKGS},org.apache.hadoop:hadoop-aws:${HADOOP_AWS_VERSION:-3.3.4}"
PKGS="${PKGS},com.amazonaws:aws-java-sdk-bundle:${AWS_SDK_BUNDLE_VERSION:-1.12.262}"
PKGS="${PKGS},io.openlineage:openlineage-spark_2.12:${OPENLINEAGE_VERSION:-1.34.0}"

case "$MODE" in
  master)
    echo ">> Iniciando Spark master"
    exec "$SPARK_HOME/bin/spark-class" org.apache.spark.deploy.master.Master \
      --host spark-master --port 7077 --webui-port 8080
    ;;
  worker)
    echo ">> Iniciando Spark worker -> ${SPARK_MASTER_URL:-spark://spark-master:7077}"
    exec "$SPARK_HOME/bin/spark-class" org.apache.spark.deploy.worker.Worker \
      "${SPARK_MASTER_URL:-spark://spark-master:7077}" --webui-port 8081
    ;;
  connect)
    echo ">> Iniciando Spark Connect server (gRPC 15002)"
    # A classe SparkConnectServer vem do pacote spark-connect (não incluso no assembly)
    SPARK_VERSION="${SPARK_VERSION:-3.5.3}"

    # Ativa OpenLineage->Marquez só quando o host "marquez" existe (perfil full)
    OL_CONF=""
    if python3 -c "import socket; socket.gethostbyname('marquez')" >/dev/null 2>&1; then
      echo ">> Marquez detectado: habilitando OpenLineage"
      OL_CONF="--conf spark.extraListeners=io.openlineage.spark.agent.OpenLineageSparkListener \
               --conf spark.openlineage.transport.type=http \
               --conf spark.openlineage.transport.url=${OPENLINEAGE_URL:-http://marquez:5000} \
               --conf spark.openlineage.namespace=databricks-curso"
    else
      echo ">> Marquez ausente: OpenLineage desabilitado (perfil core)"
    fi

    exec "$SPARK_HOME/bin/spark-submit" \
      --class org.apache.spark.sql.connect.service.SparkConnectServer \
      --name "databricks-curso-connect" \
      --packages "org.apache.spark:spark-connect_2.12:${SPARK_VERSION},${PKGS}" \
      --conf spark.jars.ivy=/opt/spark/.ivy2 \
      --conf spark.connect.grpc.binding.port=15002 \
      $OL_CONF
    ;;
  *)
    echo "SPARK_MODE inválido: $MODE (use master|worker|connect)"; exit 1
    ;;
esac
