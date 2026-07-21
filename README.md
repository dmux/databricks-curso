# Databricks Local — Curso & Treinamento 🧱

Ambiente **100% Docker** que simula uma plataforma **Databricks-on-AWS** com
ferramentas open source, para curso e treinamento de engenharia de dados.

Do desenho da arquitetura ao pipeline governado e rastreável — tudo local:

**arquitetar → provisionar (IaC) → ingerir/processar (Spark+Delta) → governar (Unity Catalog) → orquestrar (Airflow) → rastrear linhagem (OpenLineage)**

---

## Mapa: Databricks/AWS → equivalente local

| Conceito Databricks / AWS        | Equivalente local            | Acesso |
|----------------------------------|------------------------------|--------|
| Workspace / Notebooks            | **JupyterLab** (Spark Connect) | <http://localhost:8888> |
| Databricks Runtime (Spark)       | **Spark 3.5 + Delta** (Connect) | `sc://localhost:15002` |
| Unity Catalog (governança)       | **Unity Catalog OSS** + UI   | <http://localhost:3000> |
| S3 / DBFS                        | **Ministack S3**             | <http://localhost:4566> |
| AWS Glue Data Catalog / IAM/STS  | **Ministack**                | <http://localhost:4566> |
| Databricks Workflows / Jobs      | **Apache Airflow**           | <http://localhost:8082> |
| Databricks Lineage               | **OpenLineage + Marquez**    | <http://localhost:3001> |
| Design de arquitetura AWS + IaC  | **OpenArchFlow**             | <http://localhost:3002> |
| Metastore backend                | **PostgreSQL**               | `localhost:5432` |

> **Ministack** fornece um endpoint AWS único (S3 + Glue + IAM/STS), deixando o
> ambiente mais fiel ao Databricks-on-AWS real e integrado ao OpenArchFlow.

---

## Pré-requisitos

- Docker + Docker Compose v2 (`docker compose`)
- ~8 GB de RAM livres (perfil `full`); ~4 GB para o `core`
- Python 3 no host (opcional, para gerar os datasets)

## Quickstart

```bash
make setup        # cria o .env
make seed         # gera data/vendas.csv e data/clientes.csv
make up-full      # sobe TUDO (core + airflow + marquez + openarchflow)
# ou: make up     # sobe só o essencial (postgres, ministack, uc, spark, jupyter)

make uc-init      # cria o catalog "curso" + schemas bronze/silver/gold
make test         # smoke test do storage (buckets S3 + Glue no Ministack)
```

Depois abra o **JupyterLab** em <http://localhost:8888> e siga os notebooks
`notebooks/00` … `notebooks/08` (roteiro em [`docs/curso.md`](docs/curso.md)).

## Perfis

| Comando       | Serviços                                                        |
|---------------|-----------------------------------------------------------------|
| `make up`     | postgres, ministack, unity catalog (+UI), spark, jupyter        |
| `make up-full`| tudo do core + airflow + marquez + openarchflow                 |

## Comandos úteis

```bash
make ps                    # status dos serviços
make logs S=spark-connect  # logs de um serviço
make aws C="s3 ls"         # AWS CLI apontando para o Ministack
make down                  # para (mantém dados)
make clean                 # reset total (remove volumes)
```

---

## Estrutura

```
├── docker-compose.yml     # orquestração (perfis core/full)
├── .env.example           # versões, credenciais e portas
├── Makefile               # atalhos (up/down/seed/uc-init/test…)
├── config/                # spark-defaults.conf, unity catalog server.properties
├── docker/                # Dockerfiles (spark, jupyter, airflow, openarchflow)
├── scripts/               # init do postgres/ministack/unity catalog + gerador de dados
├── dags/                  # DAG Airflow do pipeline medallion
├── notebooks/             # material do curso (00–08)
├── data/                  # datasets de exemplo
└── docs/                  # roteiro de aulas e arquitetura
```

## Notas & limitações

- É um **laboratório**: credenciais fake (`test/test`), sem TLS, sem alta
  disponibilidade. Não use em produção.
- O S3 do Ministack é um emulador; o `spark-defaults.conf` usa o *directory
  committer* para escrita Delta robusta. Se notar problemas de escrita em cargas
  pesadas, esse é o ponto a ajustar (ver [`docs/arquitetura.md`](docs/arquitetura.md)).
- Detalhes de portas e versões ficam centralizados no `.env`.
