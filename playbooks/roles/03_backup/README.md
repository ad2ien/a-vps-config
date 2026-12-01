# Rclone / pcloud

## Make rclone conf

On an internet browser available environment : <https://rclone.org/pcloud/>

```bash
rclone config
```

You should get a rclone.conf file, surely in `~/.config/rclone/rclone.conf`

Copy it in the current folder

## Init Restic Repo

fill `.env` with password

```bash
./restic.sh stack init
./restic.sh volume init
```

## Start service

```bash
docker compose up -d
```

## PostgreSQL dumps

`pg-backup.sh` runs from root cron at 1:00 AM: one `pg_dump -Fc` archive per database of every running
`postgres:*` container, in `{{ app_path }}/pg-dumps/<project>__<db>__<timestamp>.dump`. `template*` and
the empty `postgres` maintenance database are skipped.

- Written as `.part`, renamed only after `pg_restore -l` reads it back, so a broken dump never reaches
  the 2:00 AM restic snapshot.
- Keeps the current dump plus `pg_dump_keep_previous` previous ones; history is in the restic snapshots.
- One `pg-backup: status=...` line per run in `/var/log/pg-backup.log`, alerted by the `pg-backup` rules.

Defaults: `pg_dump_dir`, `pg_dump_keep_previous`, `pg_dump_timeout`, `pg_dump_skip` (project names).

## Restore one database

Copy `pg-restore.sh` and the dump into the compose project directory, then run it there so
`docker compose` uses that directory's `.env` and compose file:

```bash
./pg-restore.sh <postgres-service> <database> <db-user> <dump-file>
```

All four arguments are required. The script verifies the archive, drops and recreates the database
as `db-user` (killing existing connections), then runs `pg_restore --no-owner --no-privileges`.
Use a PostgreSQL container of the dump's major version or newer.

## List snapshots

```bash
./restic.sh stack snapshots
```

## List snapshot files

```bash
./restic.sh stack ls --long SNAPSHOT_ID
```

## Restore a volume

Check the inputs first: <https://restic.readthedocs.io/en/stable/050_restore.html>
Then adjust the restic-restore service or run:

```bash
./restic.sh volume restore --include /backup-repo/VOLUME/_data/config --target / SNAPSHOT_ID
```
