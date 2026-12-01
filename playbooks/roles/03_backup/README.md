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

Restore into a container of the dump's major version or newer, after recreating the database the way the
stack does — an archive holds every schema of one database, but neither `CREATE DATABASE` (encoding,
locale) nor cluster roles, which come from `POSTGRES_USER` at init.

## List Snapshots

```bash
./restic.sh stack snapshots
```

## List Snapshots files

```bash
./restic.sh stack ls --long SNAPHOT_ID
```

## Restore

- Make sur to have all the input before doing anything <https://restic.readthedocs.io/en/stable/050_restore.html>
- Edit restic-restore service depending on what you want to restore. Ex:

```bash
./restic.sh volume restore --include /backup-repo/VOLUME/_data/config --target / SNAPHOT_ID
```
