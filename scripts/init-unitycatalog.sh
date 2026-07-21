#!/usr/bin/env bash
# ============================================================================
# Cria a estrutura inicial no Unity Catalog via REST API:
#   catalog  "curso"
#   schemas  bronze / silver / gold
#
# Uso (host): make uc-init   ou   ./scripts/init-unitycatalog.sh
# Requer que o serviço `unitycatalog` esteja de pé (porta 8080).
# ============================================================================
set -euo pipefail

UC="${UC_SERVER_URL:-http://localhost:8080}"
API="${UC}/api/2.1/unity-catalog"

echo ">> Aguardando Unity Catalog em ${UC} ..."
until curl -sf "${API}/catalogs" >/dev/null 2>&1; do sleep 2; done

create_catalog() {
  curl -sf -X POST "${API}/catalogs" \
    -H 'Content-Type: application/json' \
    -d "{\"name\": \"$1\", \"comment\": \"Catálogo do curso Databricks local\"}" \
    >/dev/null 2>&1 && echo ">> catalog criado: $1" || echo ">> catalog já existe: $1"
}

create_schema() {
  curl -sf -X POST "${API}/schemas" \
    -H 'Content-Type: application/json' \
    -d "{\"name\": \"$2\", \"catalog_name\": \"$1\"}" \
    >/dev/null 2>&1 && echo ">> schema criado: $1.$2" || echo ">> schema já existe: $1.$2"
}

create_catalog "curso"
for s in bronze silver gold; do
  create_schema "curso" "$s"
done

echo ">> init-unitycatalog concluído."
