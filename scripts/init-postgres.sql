-- Cria os bancos usados pelos serviços de metadados.
-- Executado automaticamente pelo entrypoint do Postgres (docker-entrypoint-initdb.d).
SELECT 'CREATE DATABASE unitycatalog'  WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'unitycatalog')\gexec
SELECT 'CREATE DATABASE airflow'       WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'airflow')\gexec
SELECT 'CREATE DATABASE marquez'       WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'marquez')\gexec
