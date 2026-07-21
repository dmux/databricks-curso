# JupyterLab = "workspace" de notebooks; conecta ao Spark via Spark Connect.
FROM quay.io/jupyter/scipy-notebook:2024-10-02

# Cliente Spark Connect (mesma versão do servidor) + acesso S3/Glue.
# Obs.: as operações Delta rodam no SERVIDOR (Spark Connect), então NÃO é preciso
# instalar delta-spark no cliente — usamos DataFrame .format("delta") e SQL.
# A API programática DeltaTable (forPath/merge) só funciona via Connect no
# Delta 4.0 + Spark 4.0; nesta stack (Spark 3.5 / Delta 3.2) usa-se SQL.
RUN pip install --no-cache-dir \
      "pyspark[connect]==3.5.3" \
      "boto3==1.35.36" \
      "s3fs==2024.9.0" \
      "grpcio==1.62.3" \
      "grpcio-status==1.62.3"

ENV SPARK_CONNECT_URL=sc://spark-connect:15002

WORKDIR /home/jovyan
# Sobe o JupyterLab sem token (ambiente de laboratório local)
CMD ["start-notebook.py", \
     "--NotebookApp.token=", \
     "--NotebookApp.password=", \
     "--ServerApp.root_dir=/home/jovyan"]
