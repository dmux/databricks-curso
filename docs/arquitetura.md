# Arquitetura do Ambiente

## Diagrama lógico

```
                         ┌─────────────────────────────┐
                         │        JupyterLab           │  :8888
                         │  (cliente Spark Connect)    │
                         └───────────────┬─────────────┘
                                         │ gRPC sc://:15002
                         ┌───────────────▼─────────────┐
   Airflow  :8082 ──────▶│     Spark Connect server    │──── OpenLineage ──▶ Marquez :3001
   (DAG medallion)       │  Delta + conector UC + s3a  │                     (:5000 API)
                         └───────┬───────────────┬─────┘
                                 │ catálogo       │ s3a://
                    ┌────────────▼────┐   ┌───────▼──────────┐
                    │  Unity Catalog  │   │    Ministack     │  :4566
                    │  server :8080   │   │  S3 + Glue + IAM │
                    │  UI     :3000   │   └───────┬──────────┘
                    └────────┬────────┘           │
                             │ metadata           │ deploy IaC (Terraform)
                    ┌────────▼────────┐   ┌────────▼──────────┐
                    │   PostgreSQL    │   │   OpenArchFlow    │  :3002
                    │     :5432       │   │  (NL→diagrama)    │
                    └─────────────────┘   └───────────────────┘
```

## Versões (Scala 2.12)

| Componente | Versão | Coordenada |
|------------|--------|------------|
| Spark | 3.5.3 | `apache/spark:3.5.3` |
| Spark Connect server | 3.5.3 | `org.apache.spark:spark-connect_2.12:3.5.3` |
| spark-hadoop-cloud (committers S3) | 3.5.3 | `org.apache.spark:spark-hadoop-cloud_2.12:3.5.3` |
| Delta Lake | 3.2.1 | `io.delta:delta-spark_2.12:3.2.1` |
| Conector Unity Catalog | 0.2.1 | `io.unitycatalog:unitycatalog-spark_2.12:0.2.1` |
| hadoop-aws | 3.3.4 | `org.apache.hadoop:hadoop-aws:3.3.4` |
| OpenLineage Spark | 1.34.0 | `io.openlineage:openlineage-spark_2.12:1.34.0` |

> A imagem oficial `apache/spark:3.5.3` é **Scala 2.12**; por isso usamos o
> conector UC `_2.12:0.2.1` (o `_2.13:0.3.0` exigiria um build Spark Scala 2.13).
> As versões são parametrizadas no `.env` e resolvidas pelo `docker/spark/entrypoint.sh`.

## Decisões de projeto

- **Ministack como storage S3** (sem MinIO): um endpoint AWS único
  (S3 + Glue + IAM/STS), mais fiel ao Databricks-on-AWS e alinhado ao OpenArchFlow.
- **Spark Connect** em vez de sessão local: reproduz a arquitetura
  cliente/servidor do Databricks serverless; notebooks e Airflow são só clientes.
- **directory committer** no s3a (`spark-defaults.conf`): evita renames caros e
  frágeis no S3 emulado, tornando a escrita Delta mais robusta.
- **Perfis** `core`/`full`: permitem rodar o essencial em máquinas mais fracas.

## Pontos de atenção / validação

1. **S3 emulado (Ministack) sob carga Delta pesada** — validar cedo com
   escrita/leitura de tabelas Delta grandes. Fallback: ajustar
   `fs.s3a.committer`/`fast.upload` ou reintroduzir MinIO só como data lake.
2. **Unity Catalog + endpoint S3 customizado** — o endpoint do Ministack é
   injetado via `AWS_ENDPOINT_URL`/`AWS_ENDPOINT_URL_S3` no container do UC.
   Tabelas *managed* com credential vending são o cenário mais sensível.
3. **UI do Unity Catalog** — usa a imagem oficial `unitycatalog/unitycatalog-ui`,
   que faz proxy para o host `server` (alias de rede do serviço `unitycatalog`).
4. **Estado do Ministack é efêmero** (`PERSIST_STATE=0`): buckets/Glue são
   recriados a cada `up` pelo job `ministack-init` (parte do perfil `core`).
   Não pule esse job ao subir serviços manualmente.

## Validação end-to-end (executada neste ambiente)

- ✅ Ministack sobe `healthy`; `ministack-init` cria 4 buckets S3 + 3 Glue DBs + IAM role.
- ✅ Escrita/leitura de tabela **Delta no S3 do Ministack** (job Spark local): 1000 linhas.
- ✅ **Spark Connect server** liga em `:15002` (pacotes `spark-connect` e
   `spark-hadoop-cloud` resolvidos — não vêm no assembly da imagem oficial).
- ✅ **Round-trip do cliente**: `sc://…:15002` → escrita Delta → S3 → leitura → 500 linhas.
- ✅ OpenLineage é ativado dinamicamente só quando o host `marquez` existe (perfil `full`).
