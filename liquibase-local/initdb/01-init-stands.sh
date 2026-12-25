#!/bin/bash
# Создаёт базы dev, stage, prod и накатывает одну и ту же схему core в каждую.
# Скрипты из /docker-entrypoint-initdb.d выполняются ТОЛЬКО при первом старте
# (когда том postgres-data ещё пустой). Если файл не исполняемый (типично
# для монтирования с Windows), официальный entrypoint просто сделает `source`.

set -e

psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<-'EOSQL'
CREATE DATABASE dev;
CREATE DATABASE stage;
CREATE DATABASE prod;
EOSQL

for db in dev stage prod; do
  echo "Initializing schema core in database ${db}..."
  psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$db" \
    -f /docker-entrypoint-initdb.d/sql/core-schema.sql

  # Отличие стендов (для примера с context в baseline):
  # индекс idx_products_name на dev обычный по name,
  # а на stage и prod - по lower(name), для поиска без учёта регистра.
  if [ "$db" = "dev" ]; then
    psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$db" \
      -f /docker-entrypoint-initdb.d/sql/core-index-dev.sql
  else
    psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$db" \
      -f /docker-entrypoint-initdb.d/sql/core-index-stage-prod.sql
  fi
done
