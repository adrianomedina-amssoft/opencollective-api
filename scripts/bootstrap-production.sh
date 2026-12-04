#!/bin/sh
set -eu

: "${PG_URL:?PG_URL is required}"
dump=test/dbdumps/opencollective_dvl.pgsql
if [ "$(psql "$PG_URL" -Atqc "SELECT to_regclass('public.\"SequelizeMeta\"') IS NOT NULL")" = f ]; then
  work=$(mktemp -d)
  trap 'rm -f "$work/toc" "$work/list" "$work/restore.sql"; rmdir "$work"' EXIT
  pg_restore --list "$dump" > "$work/toc"
  awk '!/ TABLE DATA / || / TABLE DATA public SequelizeMeta /' "$work/toc" > "$work/list"
  psql "$PG_URL" -v ON_ERROR_STOP=1 -c 'CREATE EXTENSION IF NOT EXISTS btree_gist; CREATE EXTENSION IF NOT EXISTS pg_trgm;'
  pg_restore --no-owner --no-acl --use-list="$work/list" --file="$work/restore.sql" "$dump"
  # pg_restore 17 emits a parameter unavailable on PostgreSQL 16.
  sed -i '/^SET transaction_timeout = 0;$/d' "$work/restore.sql"
  psql -X "$PG_URL" --single-transaction -v ON_ERROR_STOP=1 -f "$work/restore.sql"
fi
npm run db:migrate
