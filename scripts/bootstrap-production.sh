#!/bin/sh
set -eu

: "${PG_URL:?PG_URL is required}"
dump=test/dbdumps/opencollective_dvl.pgsql
if [ "$(psql "$PG_URL" -Atqc "SELECT to_regclass('public.\"SequelizeMeta\"') IS NOT NULL")" = f ]; then
  list=$(mktemp)
  trap 'rm -f "$list"' EXIT
  pg_restore --list "$dump" | awk '!/ TABLE DATA / || / TABLE DATA public SequelizeMeta /' > "$list"
  psql "$PG_URL" -v ON_ERROR_STOP=1 -c 'CREATE EXTENSION IF NOT EXISTS btree_gist; CREATE EXTENSION IF NOT EXISTS pg_trgm;'
  pg_restore --dbname="$PG_URL" --single-transaction --no-owner --no-acl --use-list="$list" "$dump"
fi
npm run db:migrate
