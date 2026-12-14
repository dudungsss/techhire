# Backup dan Restore Production

Data persisten TechHire tersimpan pada dua Docker volume:
- `techhire-prod_db_data` (external volume) — database MariaDB (`techhire`)
- `storage_data` — direktori `/var/www/html/storage` (termasuk CV & berkas lamaran di `storage/app/private`)

## Backup Database

```bash
mkdir -p /home/azureuser/backups
docker compose -f docker-compose.prod.yml --env-file .env.production exec -T db \
  sh -c 'exec mariadb-dump -u"$MYSQL_USER" -p"$MYSQL_PASSWORD" --single-transaction --routines --triggers "$MYSQL_DATABASE"' \
  | gzip > /home/azureuser/backups/techhire-db-$(date +%F-%H%M%S).sql.gz
```

## Backup Storage & Upload

```bash
docker compose -f docker-compose.prod.yml --env-file .env.production exec -T php \
  tar -czf - -C /var/www/html storage \
  > /home/azureuser/backups/techhire-storage-$(date +%F-%H%M%S).tar.gz
```

## Restore Database (Hanya Saat Pemulihan Darurat)

```bash
gunzip -c /home/azureuser/backups/techhire-db-YYYY-MM-DD-HHMMSS.sql.gz | \
  docker compose -f docker-compose.prod.yml --env-file .env.production exec -T db \
  sh -c 'exec mariadb -u"$MYSQL_USER" -p"$MYSQL_PASSWORD" "$MYSQL_DATABASE"'
```

## Restore Storage & Upload

```bash
cat /home/azureuser/backups/techhire-storage-YYYY-MM-DD-HHMMSS.tar.gz | \
  docker compose -f docker-compose.prod.yml --env-file .env.production exec -T php \
  tar -xzf - -C /var/www/html
docker compose -f docker-compose.prod.yml --env-file .env.production exec php \
  chown -R www-data:www-data /var/www/html/storage
```
