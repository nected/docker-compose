#!/bin/sh
# One-shot schema setup for Temporal, run from the temporalio/admin-tools image.
# Replaces the work the deprecated temporalio/auto-setup image did on start.
# Safe to re-run: every step is a no-op when the schema is already current.
set -eu

: "${POSTGRES_SEEDS:?POSTGRES_SEEDS is required}"
: "${POSTGRES_USER:?POSTGRES_USER is required}"
: "${SQL_PASSWORD:?SQL_PASSWORD is required}"
: "${ES_SERVER:?ES_SERVER is required}"
: "${ES_VISIBILITY_INDEX:?ES_VISIBILITY_INDEX is required}"

sql() {
  temporal-sql-tool --plugin postgres12 --ep "$POSTGRES_SEEDS" -p "${DB_PORT:-5432}" \
    -u "$POSTGRES_USER" --db "${TEMPORAL_DB:-temporal}" "$@"
}

echo "Setting up Temporal core schema in PostgreSQL..."
sql create
sql setup-schema -v 0.0
sql update-schema -d /etc/temporal/schema/postgresql/v12/temporal/versioned

echo "Setting up Temporal visibility schema in Elasticsearch..."
temporal-elasticsearch-tool setup-schema
temporal-elasticsearch-tool create-index --index "$ES_VISIBILITY_INDEX"
# Brings the mappings of an index created by an older Temporal up to date.
temporal-elasticsearch-tool update-schema --index "$ES_VISIBILITY_INDEX"

echo "Temporal schema setup complete"
