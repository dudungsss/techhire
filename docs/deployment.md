# Panduan Deployment & Rollback Production

## Prasyarat

- Direktori kerja VPS: `/home/azureuser/projects/techhire`
- File `.env.production` sudah dibuat dari `.env.production.example` dan terisi secret production.
- Cloudflare Tunnel sudah berjalan di host VPS dan mengarah ke `http://127.0.0.1:8080`.

## Deploy Awal

Pastikan volume database existing `techhire-prod_db_data` sudah tersedia pada VPS (`docker volume ls | grep techhire-prod_db_data`), atau buat baru hanya untuk instalasi awal yang benar-benar kosong (`docker volume create techhire-prod_db_data`).

```bash
cd /home/azureuser/projects/techhire
docker compose -f docker-compose.prod.yml --env-file .env.production up -d --build
docker compose -f docker-compose.prod.yml --env-file .env.production exec php php artisan migrate --force
docker compose -f docker-compose.prod.yml --env-file .env.production exec php php artisan project:cache
```

## Deploy Update dari Git

```bash
cd /home/azureuser/projects/techhire
git pull origin main
docker compose -f docker-compose.prod.yml --env-file .env.production up -d --build
docker compose -f docker-compose.prod.yml --env-file .env.production exec php php artisan migrate --force
docker compose -f docker-compose.prod.yml --env-file .env.production exec php php artisan project:cache
```

## Rollback Tanpa Menghapus Database

> **Peringatan:** Jangan pernah menjalankan `docker compose down -v` karena flag `-v` menghapus volume `db_data` dan `storage_data`.

```bash
cd /home/azureuser/projects/techhire
git log --oneline -n 5
git checkout <COMMIT_HASH_AMAN>
docker compose -f docker-compose.prod.yml --env-file .env.production up -d --build
docker compose -f docker-compose.prod.yml --env-file .env.production exec php php artisan project:cache
```
