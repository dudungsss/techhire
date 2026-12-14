# TechHire Production Architecture

## Komponen Container (`docker-compose.prod.yml`)

| Service | Container | Image / Build | Port | Volume |
|---|---|---|---|---|
| `php` | `techhire_php` | `php/Dockerfile` (`php:8.3-fpm`) | Internal `9000` | `storage_data:/var/www/html/storage` |
| `nginx` | `techhire_nginx` | `nginx/Dockerfile` (`nginx:stable-alpine`) | `127.0.0.1:8080:80` | `storage_data:/var/www/html/storage:ro` |
| `db` | `techhire_db` | `mariadb:10.11` | Internal `3306` | `techhire-prod_db_data:/var/lib/mysql` (external), `./db/conf.d:/etc/mysql/conf.d:ro` |

## Alur Trafik

1. Klien mengakses `https://techhire.site` melalui HTTPS (TLS diterminasi di Cloudflare Edge).
2. `cloudflared` di host VPS meneruskan request ke `http://127.0.0.1:8080`.
3. `techhire_nginx` melayani file statis di `/var/www/html/public` dan meneruskan request PHP ke `php:9000` melalui bridge network `techhire_net`.
4. `src/bootstrap/app.php` mengaktifkan `trustProxies(at: '*')` dan `AppServiceProvider` memaksa skema `https` pada environment `production` agar URL, aset, dan signed URL Livewire/Filament selalu menggunakan `https://techhire.site`.
5. `techhire_php` terhubung ke `techhire_db` di hostname internal `db:3306`.

## Keamanan & Konsistensi Storage

- Volume bersama `storage_data` di-mount pada `/var/www/html/storage` di container `php` (read-write) dan `nginx` (read-only). Kedua container memiliki symlink `/var/www/html/public/storage -> /var/www/html/storage/app/public`.
- CV pelamar dan berkas lamaran disimpan pada Laravel disk `local` (`storage/app/private`) dan hanya dapat diunduh melalui controller terotorisasi (`ApplicantCvController`, `ApplicationFileDownloadController`), bukan diakses langsung oleh Nginx.
- Nginx memblokir akses ke file tersembunyi (`.*` kecuali `.well-known`) serta file sensitif (`.env`, `.log`, `.sql`, `.bak`, `.yml`, `.yaml`, `.lock`, `.git`).
