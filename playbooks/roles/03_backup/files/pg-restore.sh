#!/bin/bash
# Restore a pg-backup.sh dump. Run from the compose project directory, with the
# dump file alongside it. `docker compose` picks up that directory's .env.
# Usage: ./pg-restore.sh <postgres-service> <database> <db-user> <dump-file>
set -euo pipefail

[ $# -eq 4 ] || { echo "usage: $0 <postgres-service> <database> <db-user> <dump-file>" >&2; exit 2; }
service=$1
db=$2
user=$3
dump=$4

# Fail before touching the database if the archive cannot be read.
docker compose exec -T "$service" pg_restore -l <"$dump" >/dev/null

# The archive has no CREATE DATABASE and no roles: recreate an empty, owned DB.
docker compose exec -T "$service" psql -U "$user" -d postgres -v ON_ERROR_STOP=1 <<SQL
DROP DATABASE IF EXISTS "$db" WITH (FORCE);
CREATE DATABASE "$db" OWNER "$user";
SQL

docker compose exec -T "$service" pg_restore -U "$user" -d "$db" --no-owner --no-privileges <"$dump"
