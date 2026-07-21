# Roteiro do Curso — Databricks Local

Curso hands-on de engenharia de dados usando um ambiente Databricks-like local.
Cada módulo tem um notebook em `notebooks/` e o roteiro de aula abaixo.

> Antes de começar: `make up-full && make seed && make uc-init`.

---

## Módulo 00 — Setup & Arquitetura

**Notebook:** `00-setup-e-arquitetura.ipynb`

- Visão geral da plataforma e o mapa Databricks/AWS ↔ local.
- Subir o ambiente (`make up-full`) e validar cada serviço (UC, S3, Spark).
- Objetivo: entender como as peças se conectam.

## Módulo 01 — Spark Connect básico

**Notebook:** `01-spark-connect-basico.ipynb`

- Conectar ao cluster via Spark Connect (`sc://spark-connect:15002`), como o
  Databricks serverless.
- DataFrames, transformações e agregações sobre os CSVs de exemplo.

## Módulo 02 — Delta Lake

**Notebook:** `02-delta-lake.ipynb`

- Gravar/ler tabelas Delta no data lake S3 (Ministack).
- Transações ACID, `MERGE`/UPSERT e **time travel** (histórico de versões).

## Módulo 03 — Unity Catalog

**Notebook:** `03-unity-catalog.ipynb`

- Governança: catalogs, schemas, tables e volumes.
- Tabelas geridas pelo Unity Catalog e comparação com o Databricks UC.
- UI do Unity Catalog em <http://localhost:3000>.

## Módulo 04 — Arquitetura Medallion

**Notebook:** `04-arquitetura-medallion.ipynb`

- Pipeline bronze → silver → gold em Delta sobre o S3.
- Limpeza, enriquecimento (joins) e agregações de negócio.

## Módulo 05 — AWS Glue com Ministack

**Notebook:** `05-aws-glue-ministack.ipynb`

- `boto3`/`awscli` contra o endpoint AWS local (`:4566`).
- Glue Data Catalog (databases/tables) e sua relação com o Unity Catalog.

## Módulo 06 — Orquestração com Airflow

**Notebook:** `06-orquestracao-airflow.ipynb` · **DAG:** `dags/medallion_pipeline.py`

- Disparar o pipeline medallion como um "Databricks Workflow".
- Airflow em <http://localhost:8082> (admin/admin).

## Módulo 07 — Data Lineage (OpenLineage + Marquez)

**Notebook:** `07-data-lineage-openlineage.ipynb`

- Linhagem automática emitida pelo Spark Connect para o Marquez.
- Explorar o grafo bronze→silver→gold em <http://localhost:3001>.

## Módulo 08 — Design de Arquitetura com OpenArchFlow

**Notebook:** `08-design-openarchflow.ipynb`

- Descrever a arquitetura AWS em linguagem natural → diagrama → Terraform.
- Deploy no mesmo Ministack e validação dos recursos criados.
- OpenArchFlow em <http://localhost:3002>.

---

### Sugestão de carga horária

| Bloco | Módulos | Duração |
|-------|---------|---------|
| Fundamentos Lakehouse | 00–02 | ~3h |
| Governança & Medallion | 03–04 | ~3h |
| AWS & Orquestração | 05–06 | ~3h |
| Lineage & Arquitetura | 07–08 | ~2h |
