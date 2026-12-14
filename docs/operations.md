# Operasional Harian & Troubleshooting

## Perintah Rutin

```bash
# Cek status container
docker compose -f docker-compose.prod.yml --env-file .env.production ps

# Pantau log
docker compose -f docker-compose.prod.yml --env-file .env.production logs -f php nginx db

# Refresh cache Laravel & Filament
docker compose -f docker-compose.prod.yml --env-file .env.production exec php php artisan project:cache

# Cek daftar route
docker compose -f docker-compose.prod.yml --env-file .env.production exec php php artisan route:list
```

## Catatan Keamanan Perintah Artisan

- `php artisan project:init` diblokir pada `APP_ENV=production` karena memanggil `migrate:fresh`.
- Untuk migration baru pada production, selalu gunakan `php artisan migrate --force`.
- Jangan jalankan `db:seed` sembarangan pada database production karena seeder berisi akun/data contoh development.

## Verifikasi Origin Lokal

```bash
curl -I http://127.0.0.1:8080/up
```

Endpoint `/up` merupakan health route bawaan Laravel (`bootstrap/app.php`).
