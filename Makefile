# ============================================================================
# Atalhos do ambiente Databricks local
# ============================================================================
COMPOSE = docker compose

.DEFAULT_GOAL := help
.PHONY: help setup up up-full down clean logs ps build seed uc-init aws test

help: ## Lista os comandos disponíveis
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | \
	 awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-12s\033[0m %s\n", $$1, $$2}'

setup: ## Cria o .env a partir do .env.example (se ainda não existir)
	@test -f .env || cp .env.example .env
	@echo ">> .env pronto."

up: setup ## Sobe o ambiente essencial (perfil core)
	$(COMPOSE) --profile core up -d --build

up-full: setup ## Sobe o ambiente completo (core + airflow + marquez + openarchflow)
	$(COMPOSE) --profile full up -d --build

down: ## Para os containers (mantém volumes/dados)
	$(COMPOSE) --profile full down

clean: ## Para tudo e remove volumes (reset total)
	$(COMPOSE) --profile full down -v

build: setup ## (Re)builda as imagens custom (spark/jupyter/airflow/openarchflow)
	$(COMPOSE) --profile full build

ps: ## Mostra o status dos serviços
	$(COMPOSE) ps

logs: ## Segue os logs (use: make logs S=spark-connect)
	$(COMPOSE) logs -f $(S)

uc-init: ## Cria catalog "curso" + schemas bronze/silver/gold no Unity Catalog
	./scripts/init-unitycatalog.sh

aws: ## AWS CLI apontando para o Ministack (use: make aws C="s3 ls")
	docker run --rm --network databricks-curso_databricks-net \
	  -e AWS_ACCESS_KEY_ID=test -e AWS_SECRET_ACCESS_KEY=test -e AWS_DEFAULT_REGION=us-east-1 \
	  amazon/aws-cli:2.15.30 --endpoint-url=http://ministack:4566 $(C)

seed: ## Gera os datasets de exemplo em ./data
	python3 scripts/generate_data.py

test: ## Smoke test do storage (buckets + Glue no Ministack)
	@$(MAKE) aws C="s3 ls"
	@$(MAKE) aws C="glue get-databases"
