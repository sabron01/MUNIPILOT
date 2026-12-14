#!/bin/sh
set -eu

latest_file=
latest_date=

for candidate in /dumps/*; do
  [ -f "$candidate" ] || continue
  filename=${candidate##*/}
  date=$(printf '%s\n' "$filename" | sed -nE 's/.*_([0-9]{2})_([0-9]{2})_([0-9]{4})(\.sql)?$/\3\2\1/p')
  [ -n "$date" ] || continue

  if [ -z "$latest_date" ] || [ "$date" -gt "$latest_date" ]; then
    latest_date=$date
    latest_file=$candidate
  fi
done

if [ -z "$latest_file" ]; then
  echo "No dated database backup found in /dumps" >&2
  exit 1
fi

echo "Restoring latest database backup: ${latest_file##*/}"

dropdb \
  --if-exists \
  --force \
  --username="$POSTGRES_USER" \
  --host=postgres \
  --maintenance-db=template1 \
  "$POSTGRES_DB"

createdb \
  --username="$POSTGRES_USER" \
  --host=postgres \
  --owner="$POSTGRES_USER" \
  "$POSTGRES_DB"

case "$latest_file" in
  *.sql)
    psql \
      --set ON_ERROR_STOP=1 \
      --username="$POSTGRES_USER" \
      --host=postgres \
      --dbname="$POSTGRES_DB" \
      --file="$latest_file"
    ;;
  *)
    pg_restore \
      --exit-on-error \
      --no-owner \
      --no-acl \
      --username="$POSTGRES_USER" \
      --host=postgres \
      --dbname="$POSTGRES_DB" \
      "$latest_file"
    ;;
esac
