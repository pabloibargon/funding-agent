#!/usr/bin/env bash
set -euo pipefail

case "$LOAD_SAMPLE" in
  0|1) ;;
  *) echo "LOAD_SAMPLE must be 0 or 1" >&2; exit 1 ;;
esac

# Never overwrite an existing catalogue, including an intentionally empty one.
initialized=$(psql -XAt -v ON_ERROR_STOP=1 -c "
  SELECT to_regclass('public.records') IS NOT NULL
      OR to_regclass('funding.question') IS NOT NULL")
if [[ $initialized == t ]]; then
  echo "Existing database detected. Keeping its contents."
  exit 0
fi

if [[ $LOAD_SAMPLE == 1 ]]; then
  cd /database
  sha256sum -c SHA256SUMS
  cat grants.dump.?? | pg_restore --no-owner --no-acl --exit-on-error --single-transaction -d "$PGDATABASE"
  psql -X -v ON_ERROR_STOP=1 -c ANALYZE
else
  {
    sed 's/{dimensions}/768/g' /crawlstr.sql
    cat /funding.sql
  } | psql -X -v ON_ERROR_STOP=1 --single-transaction -f -
fi
