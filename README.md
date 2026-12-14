# TechHire

Platform rekrutmen berbasis web dan REST API yang menghubungkan pencari kerja (**Applicant**) dengan perusahaan (**Recruiter**) serta dikelola melalui **Filament Admin Panel**.

- **Repository:** `https://github.com/dudungsss/techhire`
- **Production Domain:** `https://techhire.site`
- **Target Deployment:** Ubuntu VPS dengan Docker Compose dan Cloudflare Tunnel (`http://127.0.0.1:8080`)

---

## 1. Ringkasan dan Fitur TechHire

TechHire berjalan dalam satu ekosistem Laravel dengan tiga area utama:

- **Web Portal & REST API (`routes/web.php`, `routes/api.php`):**
  - Autentikasi & otorisasi berbasis role (`APPLICANT`, `RECRUITER`, `ADMIN`, `SUPER_ADMIN`) dengan Laravel Sanctum (`^4.0`) dan rate limiting login/registrasi.
  - **Applicant:** manajemen profil, unggah & unduh CV privat (`local` disk), portofolio, manajemen keahlian, katalog & filter lowongan, pengajuan lamaran, riwayat lamaran, respons undangan wawancara.
  - **Recruiter:** profil recruiter & perusahaan, verifikasi recruiter, pembuatan/publikasi/penarikan lowongan, konfigurasi skill wajib, daftar pelamar, screening & perubahan status lamaran, undangan wawancara.
  - **Skill Matching System:** perhitungan kecocokan skill (`matched_skills`, `missing_skills`, `match_score`) saat melamar dan disimpan sebagai snapshot pada lamaran.
  - **Notification System:** notifikasi internal lamaran baru, perubahan status, dan undangan/respons wawancara (`unread`, `markAsRead`, `markAllAsRead`).
- **Administration Panel (`Filament ^3.3` di `/admin`):**
  - Manajemen master data (`Category`, `Skill`), `Pekerjaan`, `RecruiterProfile`, `User`, role & permission (`filament-shield`), serta activity log (`filament-logger`).

---

## 2. Arsitektur dan Technology Stack

```text
Browser (HTTPS)
   │
   ▼
Cloudflare Edge (TLS Termination)
   │
   ▼  Cloudflare Tunnel (cloudflared on VPS)
http://127.0.0.1:8080
   │
   ▼
Nginx (techhire_nginx :80, alpine)
   │  FastCGI (php:9000 via Docker bridge network techhire_net)
   ▼
PHP-FPM 8.3 (techhire_php) ──► Storage Volume (storage_data)
   │
   ▼  Internal Docker network (port 3306, tidak diekspos publik)
MariaDB 10.11 (techhire_db) ──► Database Volume (db_data)
```

| Komponen | Teknologi & Versi Aktual |
|---|---|
| Framework | Laravel `^12.0` |
| Bahasa | PHP `8.3` (`php:8.3-fpm`, requirement `^8.2`) |
| Autentikasi API | Laravel Sanctum `^4.0` |
| Admin Panel | Filament `^3.3` |
| Database | MariaDB `10.11` |
| Web Server | Nginx (`nginx:stable-alpine`) |
| Frontend Build | Vite `^6.4.6`, Tailwind CSS `^3.4.19` |
| Testing | Pest `^3.8` |
| Timezone | `Asia/Jakarta` |
| Reverse Proxy / Tunnel | Cloudflare Tunnel (`cloudflared` di host VPS) |

---

## 3. Prasyarat VPS

- Ubuntu Server (22.04 / 24.04 LTS)
- Docker Engine dan Docker Compose v2 (`docker compose version`)
- Git
- Cloudflare Tunnel (`cloudflared`) sudah terpasang dan aktif di host VPS meneruskan trafik ke `http://127.0.0.1:8080`

---

## 4. Struktur Repository

```text
techhire/
├── db/
│   └── conf.d/
│       └── my.cnf              # Konfigurasi MariaDB 10.11
├── docs/
│   ├── architecture.md         # Detail arsitektur & jaringan
│   ├── backup-restore.md       # Prosedur backup & restore aman
│   ├── deployment.md           # Panduan deploy & rollback
│   ├── operations.md           # Operasional harian & Artisan
│   └── testing/                # Dokumentasi tahapan testing
├── nginx/
│   ├── Dockerfile              # Build Nginx + Vite production assets
│   └── default.conf            # Virtual host HTTP :80 untuk Tunnel
├── php/
│   ├── Dockerfile              # Build PHP-FPM 8.3 + Composer + Vite
│   ├── docker-entrypoint.sh    # Entrypoint production (tanpa reset DB)
│   ├── local.ini               # Konfigurasi PHP & OPcache production
│   └── www.conf                # Konfigurasi pool PHP-FPM
├── src/                        # Kode sumber aplikasi Laravel
├── .env.production.example     # Template environment production (tanpa secret)
├── .gitignore
└── docker-compose.prod.yml     # Orkestrasi container production
```

---

## 5. Environment Variables (Tanpa Nilai Rahasia)

Template tersedia di [.env.production.example](.env.production.example). Variabel utama:

- `APP_ENV=production`, `APP_DEBUG=false`, `APP_TIMEZONE=Asia/Jakarta`
- `APP_URL=https://techhire.site`, `ASSET_URL=https://techhire.site`
- `APP_KEY` — kunci enkripsi Laravel (`base64:...`)
- `DB_CONNECTION=mariadb`, `DB_HOST=db`, `DB_PORT=3306`, `DB_DATABASE=techhire`, `DB_USERNAME=techhire_user`, `DB_PASSWORD`
- `MYSQL_DATABASE`, `MYSQL_USER`, `MYSQL_PASSWORD`, `MYSQL_ROOT_PASSWORD` (untuk inisialisasi container MariaDB)
- `SESSION_DRIVER=database`, `SESSION_ENCRYPT=true`, `SESSION_DOMAIN=techhire.site`, `SESSION_SECURE_COOKIE=true`

---

## 6. Persiapan Secret di VPS

Jalankan di direktori project pada VPS (misalnya `/home/azureuser/projects/techhire`):

```bash
cp .env.production.example .env.production
chmod 600 .env.production
```

Isi `.env.production` dengan credential production yang kuat:

- **Jika production sudah memiliki `APP_KEY`:** pertahankan `APP_KEY` lama agar session, cookie, dan data terenkripsi tetap valid.
- **Jika instalasi baru:** generate key acak 32 byte base64, misalnya:
  ```bash
  echo "base64:$(openssl rand -base64 32)"
  ```
- Isi `DB_PASSWORD`, `MYSQL_PASSWORD`, dan `MYSQL_ROOT_PASSWORD` dengan password acak yang kuat.
- **Jangan pernah** commit `.env.production` ke Git.

---

## 7. Build dan Menjalankan Docker Compose Production

`docker-compose.prod.yml` menggunakan external volume `techhire-prod_db_data` agar database production yang sudah ada pada VPS tidak tertimpa atau terganti volume baru secara tidak sengaja.

Verifikasi terlebih dahulu volume database pada VPS:

```bash
docker volume ls | grep techhire-prod_db_data
```

> **Catatan instalasi baru (jika belum ada database sama sekali):** buat volume terlebih dahulu dengan `docker volume create techhire-prod_db_data`. Jangan pernah menghapus volume yang sudah berisi data production.

Build dan jalankan container:

```bash
docker compose -f docker-compose.prod.yml --env-file .env.production up -d --build
```

Verifikasi bahwa:
- `techhire_db` berstatus `healthy` dan tidak mengekspos port ke publik.
- `techhire_nginx` hanya bind ke `127.0.0.1:8080->80/tcp`.
- `techhire_php` berjalan foreground (`php-fpm -F`).

---

## 8. Migration Aman

Entrypoint container **tidak** menjalankan `migrate:fresh`, `db:wipe`, `project:init`, atau seeder otomatis. Jalankan migration secara eksplisit setelah container berjalan:

```bash
docker compose -f docker-compose.prod.yml --env-file .env.production exec php php artisan migrate --force
```

---

## 9. Status Container dan Log

```bash
docker compose -f docker-compose.prod.yml --env-file .env.production ps
docker compose -f docker-compose.prod.yml --env-file .env.production logs -f php nginx db
```

---

## 10. Deployment Versi Baru dari Git

```bash
cd /home/azureuser/projects/techhire
git pull origin main
docker compose -f docker-compose.prod.yml --env-file .env.production up -d --build
docker compose -f docker-compose.prod.yml --env-file .env.production exec php php artisan migrate --force
docker compose -f docker-compose.prod.yml --env-file .env.production exec php php artisan project:cache
```

Detail lengkap tersedia di [docs/deployment.md](docs/deployment.md).

---

## 11. Rollback Aplikasi Tanpa Menghapus Database

**DILARANG** menjalankan `docker compose down -v` karena akan menghapus volume `db_data` dan `storage_data`.

```bash
cd /home/azureuser/projects/techhire
git checkout <commit-atau-tag-sebelumnya>
docker compose -f docker-compose.prod.yml --env-file .env.production up -d --build
docker compose -f docker-compose.prod.yml --env-file .env.production exec php php artisan project:cache
```

Jika rilis baru menyertakan perubahan skema database yang tidak kompatibel mundur, restore backup database terlebih dahulu sesuai [docs/backup-restore.md](docs/backup-restore.md).

---

## 12. Backup dan Restore

- **Database (`db_data`):** dump menggunakan `mariadb-dump` dari container `db`.
- **Upload & Storage (`storage_data`):** arsipkan `/var/www/html/storage` (termasuk `storage/app/private` untuk CV dan berkas lamaran).

Lihat perintah lengkap di [docs/backup-restore.md](docs/backup-restore.md).

---

## 13. Cloudflare Tunnel dan DNS

- TLS publik (`https://techhire.site`) ditangani sepenuhnya oleh Cloudflare Edge.
- Service `cloudflared` di host VPS meneruskan trafik ke origin HTTP lokal `http://127.0.0.1:8080`.
- Pastikan DNS Cloudflare memiliki record CNAME untuk `techhire.site` (dan `www.techhire.site` jika digunakan) mengarah ke `<TUNNEL_ID>.cfargotunnel.com` dengan status **Proxied**.
- Jangan menyimpan tunnel token atau file credentials `.json` di dalam repository.

---

## 14. Troubleshooting

- **502 Bad Gateway dari Cloudflare:** pastikan `cloudflared` aktif di VPS dan `curl -I http://127.0.0.1:8080` merespons dari Nginx.
- **Mixed Content / Redirect Loop HTTPS:** pastikan `APP_URL=https://techhire.site` dan `trustProxies(at: '*')` aktif di `src/bootstrap/app.php`.
- **Permission Denied pada `storage/`:** jalankan `docker compose -f docker-compose.prod.yml --env-file .env.production exec php chown -R www-data:www-data storage bootstrap/cache`.
- **Container `php` gagal start dengan error `APP_KEY`:** isi `APP_KEY` di `.env.production`.

Panduan operasional lanjutan ada di [docs/operations.md](docs/operations.md).

---

## 15. Checklist Keamanan Rilis

- [ ] `.env.production` ada di VPS (`chmod 600`) dan tidak dilacak Git.
- [ ] `APP_ENV=production` dan `APP_DEBUG=false`.
- [ ] `APP_KEY`, `DB_PASSWORD`, `MYSQL_PASSWORD`, dan `MYSQL_ROOT_PASSWORD` unik & kuat.
- [ ] `docker-compose.prod.yml` hanya mengekspos `127.0.0.1:8080:80` untuk Nginx; port `3306` MariaDB tidak diekspos ke host.
- [ ] Tidak ada `Xdebug`, `project:init`, `migrate:fresh`, atau credential default di image/entrypoint production.
- [ ] Backup `db_data` dan `storage_data` telah diuji sebelum rilis.
