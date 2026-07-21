#!/bin/sh
# ============================================================================
# Provisiona a "conta AWS" local no Ministack:
#   - buckets S3 do data lake (arquitetura medallion) + warehouse do UC
#   - um Glue database (equivalente ao AWS Glue Data Catalog / Unity Catalog)
#   - uma role IAM de exemplo
#
# Rodado como job one-shot pelo serviço `ministack-init`.
# ============================================================================
set -e

ENDPOINT="${AWS_ENDPOINT_URL:-http://ministack:4566}"
AWS="aws --endpoint-url=${ENDPOINT}"

echo ">> Aguardando Ministack em ${ENDPOINT} ..."
until $AWS s3 ls >/dev/null 2>&1; do sleep 2; done
echo ">> Ministack pronto."

# ---- Buckets S3 (data lake medallion) -------------------------------------
for b in "$BUCKET_BRONZE" "$BUCKET_SILVER" "$BUCKET_GOLD" "$BUCKET_WAREHOUSE"; do
  if $AWS s3 ls "s3://${b}" >/dev/null 2>&1; then
    echo ">> bucket já existe: ${b}"
  else
    $AWS s3 mb "s3://${b}"
    echo ">> bucket criado: ${b}"
  fi
done

# ---- Glue Data Catalog (databases) ----------------------------------------
for db in bronze silver gold; do
  $AWS glue create-database --database-input "Name=${db}" 2>/dev/null \
    && echo ">> glue database criado: ${db}" \
    || echo ">> glue database já existe: ${db}"
done

# ---- IAM role de exemplo (demonstração de governança) ---------------------
$AWS iam create-role \
  --role-name databricks-curso-role \
  --assume-role-policy-document '{"Version":"2012-10-17","Statement":[{"Effect":"Allow","Principal":{"Service":"glue.amazonaws.com"},"Action":"sts:AssumeRole"}]}' \
  2>/dev/null && echo ">> IAM role criada: databricks-curso-role" \
  || echo ">> IAM role já existe: databricks-curso-role"

echo ">> init-ministack concluído."
