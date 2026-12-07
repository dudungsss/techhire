# 🚀 TechHire 2027

### Connecting Talent with Opportunity.

**TechHire** adalah platform recruitment berbasis web yang menghubungkan pencari kerja (*Applicant*) dengan perusahaan (*Recruiter*) dalam satu ekosistem.

Platform ini menyediakan proses rekrutmen terintegrasi, mulai dari pengelolaan profil kandidat, publikasi lowongan, pencocokan keterampilan, pengelolaan lamaran, screening, hingga penjadwalan interview.

TechHire dibangun menggunakan Laravel dengan REST API, Filament Admin Panel, dan Docker-based development environment.

---

## 📑 Table of Contents

- [Overview](#-overview)
- [Core Features](#-core-features)
- [User Roles](#-user-roles)
- [Recruitment Workflow](#-recruitment-workflow)
- [System Architecture](#-system-architecture)
- [Technology Stack](#-technology-stack)
- [Project Structure](#-project-structure)
- [Getting Started](#-getting-started)
- [Environment Configuration](#-environment-configuration)
- [Application Access](#-application-access)
- [API Overview](#-api-overview)
- [Development Commands](#-development-commands)
- [Testing](#-testing)
- [Security](#-security-considerations)
- [Documentation](#-documentation)

---

## 📖 Overview

TechHire bertujuan menyederhanakan proses recruitment melalui satu platform terintegrasi.

Platform ini memiliki tiga fokus utama:

**1. Applicant Platform**

Membantu pencari kerja mengelola profil profesional, menemukan pekerjaan, dan mengikuti proses seleksi.

**2. Recruiter Platform**

Membantu perusahaan mengelola profil perusahaan, mempublikasikan lowongan, menyeleksi kandidat, dan mengatur interview.

**3. Administration Platform**

Menyediakan pengelolaan data master, pengguna, hak akses, dan administrasi sistem melalui Filament Admin Panel.

Seluruh komponen aplikasi berjalan dalam satu ekosistem Laravel.

---

## ✨ Core Features

### 👤 Applicant Management

Pengelolaan identitas dan informasi profesional pencari kerja.

- Applicant registration and authentication.
- Personal profile management.
- CV upload and private download.
- Portfolio management.
- Skills management.
- Job catalog and filtering.
- Job application submission.
- Application tracking.
- Interview invitation and response.
- Notification management.

### 🏢 Recruiter Management

Pengelolaan perusahaan dan aktivitas recruitment.

- Recruiter profile management.
- Company profile management.
- Recruiter verification status.
- Job vacancy management.
- Job publishing and withdrawal.
- Required skills configuration.
- Applicant listing.
- Application screening.
- Candidate status management.
- Interview scheduling and invitations.

### 🎯 Job Matching System

Sistem pencocokan keterampilan antara kandidat dan kebutuhan pekerjaan.

Fitur matching meliputi:

- Matched skills.
- Missing skills.
- Skill match score.
- Required skills comparison.
- Matching result snapshot.

Hasil matching disimpan ketika kandidat mengirim lamaran.

Dengan demikian, hasil evaluasi tetap konsisten meskipun profil kandidat berubah.

### 🔔 Notification System

Notifikasi internal untuk aktivitas recruitment.

- New application notification.
- Application status updates.
- Interview invitation notification.
- Interview response notification.
- Read and unread notifications.
- Mark notification as read.
- Mark all notifications as read.
- Unread notification counter.

### 🛠 Administration Panel

Administrasi sistem menggunakan Filament v3.

Cakupan administrasi meliputi:

- User management.
- Role and permission management.
- Job category management.
- Skills master data.
- System administration.
- Activity logging.

---

## 👥 User Roles

| Role | Responsibility |
|---|---|
| `APPLICANT` | Mencari pekerjaan dan mengirim lamaran. |
| `RECRUITER` | Mengelola perusahaan dan proses recruitment. |
| `ADMIN` | Mengelola administrasi platform. |
| `SUPER_ADMIN` | Memiliki akses administrasi tertinggi. |

Sistem menggunakan role-based authorization untuk membatasi akses berdasarkan peran pengguna.

---

## 🔄 Recruitment Workflow

### Applicant Workflow

1. Applicant melakukan registrasi.
2. Applicant melengkapi profil profesional.
3. Applicant mengunggah CV dan portfolio.
4. Applicant menambahkan keterampilan.
5. Applicant mencari lowongan pekerjaan.
6. Applicant melihat detail pekerjaan.
7. Applicant mengirim lamaran.
8. Sistem menjalankan skill matching.
9. Applicant menerima pembaruan status.
10. Applicant menerima dan merespons undangan interview.

### Recruiter Workflow

1. Recruiter melakukan registrasi.
2. Recruiter melengkapi profil.
3. Recruiter mengisi informasi perusahaan.
4. Recruiter melalui proses verifikasi.
5. Recruiter membuat lowongan pekerjaan.
6. Recruiter menentukan keterampilan yang dibutuhkan.
7. Recruiter mempublikasikan lowongan.
8. Recruiter menerima lamaran kandidat.
9. Recruiter melakukan screening.
10. Recruiter memperbarui status lamaran.
11. Recruiter mengirim undangan interview.

### Application Lifecycle

| Status | Description |
|---|---|
| `PENDING` | Lamaran baru diterima. |
| `REVIEWED` | Lamaran telah ditinjau. |
| `SHORTLISTED` | Kandidat masuk daftar pilihan. |
| `ACCEPTED` | Kandidat diterima. |
| `REJECTED` | Kandidat ditolak. |

### Job Lifecycle

| Status | Description |
|---|---|
| `DRAFT` | Lowongan belum dipublikasikan. |
| `PUBLISHED` | Lowongan tersedia untuk kandidat. |
| `WITHDRAWN` | Lowongan ditarik oleh recruiter. |

---

## 🏗 System Architecture

TechHire menggunakan arsitektur aplikasi terintegrasi dengan pemisahan tanggung jawab antara web server, application server, dan database.

### Architecture Overview

```text
                 CLIENT / BROWSER
                        |
                        |
                 HTTPS / HTTP
                        |
                        v
                 +-------------+
                 |    NGINX    |
                 | Reverse Proxy|
                 +-------------+
                        |
                        |
                        v
                 +-------------+
                 |  PHP-FPM    |
                 |   Laravel   |
                 +-------------+
                   /    |    \
                  /     |     \
                 v      v      v
              Web UI   REST   Filament
                       API     Admin
                        |
                        v
                 +-------------+
                 |   MARIADB   |
                 |  Database   |
                 +-------------+

               Optional Integration
                        |
                        v
                  CLOUDFLARE
                    TUNNEL
```

### Application Layer

Laravel menjadi pusat pemrosesan aplikasi.

Komponen utamanya:

- Web application.
- REST API.
- Authentication and authorization.
- Business logic.
- Application services.
- Filament Admin Panel.
- Database integration.

### Web Server Layer

Nginx bertugas sebagai reverse proxy dan web server.

Konfigurasi mendukung:

- HTTP to HTTPS redirection.
- HTTPS connections.
- PHP-FPM integration.
- Laravel public directory.
- SSL certificate configuration.

### Database Layer

MariaDB menyimpan data aplikasi.

Konfigurasi database mencakup:

- Relational database.
- Foreign key constraints.
- Database migrations.
- Database seeders.
- UTF-8 MB4 support.
- Persistent Docker volume.

### Optional Deployment Layer

Cloudflare Tunnel tersedia sebagai konfigurasi tambahan.

Komponen ini dapat digunakan untuk menghubungkan aplikasi dengan hostname publik tanpa mengekspos koneksi lokal secara langsung.

Konfigurasi tunnel membutuhkan kredensial dan hostname milik pengguna.

---

## 🛠 Technology Stack

| Component | Technology |
|---|---|
| Backend Framework | Laravel 12 |
| Programming Language | PHP 8.3 |
| Authentication | Laravel Sanctum 4 |
| Administration Panel | Filament 3 |
| Database | MariaDB 10.11 |
| Web Server | Nginx |
| Application Server | PHP-FPM |
| Containerization | Docker |
| Container Orchestration | Docker Compose |
| Frontend Build Tool | Vite 6 |
| CSS Framework | Tailwind CSS 3 |
| JavaScript Runtime | Node.js / NPM |
| Dependency Manager | Composer |
| Automated Testing | Pest 3 |
| Timezone | Asia/Jakarta |
| Optional Tunneling | Cloudflare Tunnel |

Frontend assets dikelola dalam aplikasi Laravel melalui Vite dan Tailwind CSS.

Tidak ada folder frontend terpisah pada struktur repository saat ini.

---

## 📁 Project Structure

```text
techhire-2027/
│
├── cloudflared/
│   └── config.yml
│
├── cvkutest/
│
├── db/
│   ├── conf.d/
│   │   └── my.cnf
│   └── data/
│
├── docs/
│
├── nginx/
│   ├── ssl/
│   ├── Dockerfile
│   └── default.conf
│
├── php/
│   ├── Dockerfile
│   ├── docker-entrypoint.sh
│   └── local.ini
│
├── src/
│   ├── app/
│   │   ├── Filament/
│   │   ├── Http/
│   │   │   ├── Controllers/
│   │   │   │   └── Api/
│   │   │   ├── Middleware/
│   │   │   └── Requests/
│   │   ├── Models/
│   │   └── Services/
│   │
│   ├── bootstrap/
│   ├── config/
│   ├── database/
│   │   ├── factories/
│   │   ├── migrations/
│   │   └── seeders/
│   │
│   ├── public/
│   ├── resources/
│   ├── routes/
│   │   └── api.php
│   │
│   ├── storage/
│   ├── tests/
│   ├── composer.json
│   ├── package.json
│   └── artisan
│
├── .gitignore
├── docker-compose.yml
├── cv-download.pdf
└── README.md
```

### Directory Responsibilities

| Directory | Responsibility |
|---|---|
| `cloudflared/` | Cloudflare Tunnel configuration. |
| `cvkutest/` | CV-related testing resources. |
| `db/conf.d/` | MariaDB configuration. |
| `db/data/` | Persistent database data. |
| `docs/` | Project documentation. |
| `nginx/` | Nginx configuration and SSL files. |
| `php/` | PHP-FPM image and initialization scripts. |
| `src/` | Main Laravel application. |
| `src/app/` | Application logic and business services. |
| `src/database/` | Migrations, factories, and seeders. |
| `src/resources/` | Frontend resources and application views. |
| `src/routes/` | Application routing. |
| `src/tests/` | Automated tests. |

---

## ⚙️ Getting Started

### Requirements

Pastikan perangkat sudah memiliki:

- Git
- Docker
- Docker Compose v2
- Internet connection

### 1. Clone Repository

```bash
git clone https://github.com/awanawin/techhire-2027.git

cd techhire-2027
```

### 2. Configure Local Hostname

Aplikasi menggunakan hostname lokal:

```text
techhire.test
```

Tambahkan konfigurasi berikut pada hosts file:

```text
127.0.0.1 techhire.test
```

Lokasi hosts file:

**Windows**

```text
C:\Windows\System32\drivers\etc\hosts
```

**Linux**

```text
/etc/hosts
```

### 3. Configure SSL

Nginx membutuhkan sertifikat berikut:

```text
nginx/ssl/
├── techhire.test.crt
└── techhire.test.key
```

Gunakan sertifikat lokal untuk development.

Jangan gunakan private key development pada production.

### 4. Build and Start Containers

Jalankan dari root repository:

```bash
docker compose up -d --build
```

Perintah ini menjalankan tiga service utama:

- PHP-FPM
- Nginx
- MariaDB

### 5. Check Container Status

```bash
docker compose ps
```

Periksa log jika terdapat masalah:

```bash
docker compose logs -f
```

### 6. Initialize Application

Container PHP memiliki entrypoint otomatis.

Proses bootstrap mencakup:

- Laravel project initialization jika direktori aplikasi kosong.
- Composer dependency installation.
- Application key initialization.
- Database connection check.
- Database migrations.
- Project initialization command.
- Storage symbolic link creation.

Tunggu proses initialization selesai sebelum mengakses aplikasi.

### 7. Run Database Seeders

Jika membutuhkan data contoh:

```bash
docker compose exec php php artisan db:seed
```

Pastikan seeder tersedia dan sesuai kebutuhan.

---

## 🔧 Environment Configuration

Konfigurasi aplikasi menggunakan environment variables Laravel.

Beberapa variabel utama:

| Variable | Description |
|---|---|
| `APP_NAME` | Nama aplikasi. |
| `APP_ENV` | Application environment. |
| `APP_KEY` | Application encryption key. |
| `APP_DEBUG` | Debug mode. |
| `APP_URL` | Application base URL. |
| `APP_TIMEZONE` | Application timezone. |
| `DB_CONNECTION` | Database driver. |
| `DB_HOST` | Database hostname. |
| `DB_PORT` | Database port. |
| `DB_DATABASE` | Database name. |
| `DB_USERNAME` | Database username. |
| `DB_PASSWORD` | Database password. |

Database menggunakan hostname service Docker:

```env
DB_CONNECTION=mariadb
DB_HOST=db
DB_PORT=3306
```

Jangan menggunakan `localhost` sebagai database hostname dari dalam container PHP.

> **Important:** Entry point PHP saat ini menulis ulang `src/.env` ketika container dijalankan. Perbaiki perilaku tersebut sebelum mengandalkan perubahan konfigurasi manual.

---

## 🌐 Application Access

Setelah seluruh container berjalan:

| Service | URL |
|---|---|
| Web Application | https://techhire.test |
| REST API | https://techhire.test/api |
| HTTP | http://techhire.test |
| Database | localhost:13306 |

HTTP akan diarahkan ke HTTPS oleh Nginx.

Browser mungkin menampilkan peringatan jika sertifikat lokal belum dipercaya.

---

## 🔌 API Overview

TechHire menyediakan REST API untuk integrasi dan komunikasi antarkomponen aplikasi.

**Development Base URL**

```text
https://techhire.test/api
```

### Authentication

| Method | Endpoint | Description |
|---|---|---|
| POST | `/register` | User registration |
| POST | `/login` | User login |
| POST | `/logout` | User logout |
| GET | `/user` | Authenticated user |

### Applicant

| Method | Endpoint | Description |
|---|---|---|
| GET, PUT | `/applicant/profile` | Applicant profile |
| GET, POST | `/applicant/cv` | CV management |
| GET | `/applicant/cv/download` | CV download |
| GET, POST, DELETE | `/applicant/portfolio` | Portfolio management |
| GET, POST, DELETE | `/applicant/skills` | Skills management |
| GET | `/applicant/interviews` | Interview listing |
| PATCH | `/applicant/interviews/{id}/respond` | Interview response |

### Job Catalog

| Method | Endpoint | Description |
|---|---|---|
| GET | `/jobs` | Job listing |
| GET | `/jobs/{id}` | Job details |
| POST | `/jobs/{id}/applications` | Submit application |

### Recruiter

| Method | Endpoint | Description |
|---|---|---|
| GET | `/recruiter/profile` | Recruiter profile |
| GET, POST | `/recruiter/company` | Company management |
| GET, POST | `/recruiter/jobs` | Job listing and creation |
| GET, PUT | `/recruiter/jobs/{id}` | Job details and update |
| PATCH | `/recruiter/jobs/{id}/publish` | Publish job |
| PATCH | `/recruiter/jobs/{id}/withdraw` | Withdraw job |
| GET | `/recruiter/jobs/{id}/applications` | Applicant listing |
| PATCH | `/recruiter/applications/{id}/status` | Update application |
| POST | `/recruiter/applications/{id}/interviews` | Create interview |

### Notifications

| Method | Endpoint | Description |
|---|---|---|
| GET | `/notifications` | Notification listing |
| GET | `/notifications/{id}` | Notification details |
| PATCH | `/notifications/{id}/read` | Mark as read |
| PATCH | `/notifications/read-all` | Mark all as read |

Daftar tersebut merupakan ringkasan endpoint utama.

Gunakan perintah berikut untuk melihat seluruh route:

```bash
docker compose exec php php artisan route:list --path=api
```

---

## ⌨️ Development Commands

Jalankan perintah Laravel melalui container PHP.

### Laravel Artisan

```bash
docker compose exec php php artisan
```

### Database Migration

```bash
docker compose exec php php artisan migrate
```

### Fresh Migration and Seeding

```bash
docker compose exec php php artisan migrate:fresh --seed
```

**Warning:** Perintah tersebut menghapus tabel dan data database sebelum migrasi ulang.

### Clear Application Cache

```bash
docker compose exec php php artisan optimize:clear
```

### Generate Application Key

```bash
docker compose exec php php artisan key:generate
```

### Install Frontend Dependencies

```bash
docker compose exec php npm install
```

### Build Frontend Assets

```bash
docker compose exec php npm run build
```

### Stop Containers

```bash
docker compose down
```

### Restart Containers

```bash
docker compose restart
```

### View Logs

```bash
docker compose logs -f php nginx db
```

---

## 🧪 Testing

TechHire menggunakan Pest sebagai testing framework.

### Run Application Tests

```bash
docker compose exec php php artisan test
```

### Run Pest Directly

```bash
docker compose exec php ./vendor/bin/pest
```

### Test API Manually

Contoh login:

```bash
curl -sk -X POST https://techhire.test/api/login \
  -H "Accept: application/json" \
  -H "Content-Type: application/json" \
  -d '{
    "email": "applicant.test@techhire.test",
    "password": "TechHire123!"
  }'
```

Contoh authenticated request:

```bash
curl -sk https://techhire.test/api/jobs \
  -H "Accept: application/json" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

Flag `-k` digunakan untuk melewati verifikasi sertifikat TLS lokal.

Jangan gunakan flag tersebut untuk koneksi production.

---

## 🔒 Security Considerations

TechHire menerapkan beberapa mekanisme keamanan:

- Laravel Sanctum authentication.
- Role-based authorization.
- Protected API endpoints.
- Request validation.
- Resource ownership validation.
- Private CV storage.
- Database transactions.
- Application status transition validation.
- Interview response validation.

### Security Guidelines

- Jangan commit file `.env`.
- Jangan commit database credentials.
- Jangan commit private SSL keys.
- Jangan mempublikasikan Cloudflare credentials.
- Gunakan password database yang kuat.
- Gunakan application key yang unik.
- Nonaktifkan debug mode pada production.
- Batasi akses file CV berdasarkan kepemilikan.
- Gunakan HTTPS untuk seluruh koneksi production.

**Deployment Warning:** Konfigurasi Docker saat ini masih menggunakan credential development yang tertanam dalam konfigurasi. Ganti seluruh credential dan pindahkan secret ke environment yang aman sebelum deployment publik.

---

## 📚 Documentation

Dokumentasi tambahan tersedia pada direktori:

```text
docs/
```

Konfigurasi infrastruktur tersedia pada:

```text
docker-compose.yml
php/
nginx/
db/conf.d/
cloudflared/
```

Dokumentasi API dan implementasi fitur dapat ditelusuri melalui:

```text
src/routes/
src/app/
src/database/
src/tests/
```

---

## 🎯 Project Scope

TechHire dikembangkan sebagai platform recruitment terintegrasi.

Cakupan pengembangan mencakup:

- Applicant management.
- Recruiter management.
- Company management.
- Job management.
- Job discovery.
- Application management.
- Skill matching.
- Candidate screening.
- Interview management.
- Notification system.
- Administration panel.
- REST API.
- Containerized infrastructure.

---

## 📌 Development Notes

Project ini menggunakan pendekatan modular dalam Laravel.

Setiap modul memiliki tanggung jawab masing-masing.

Infrastruktur menggunakan Docker Compose untuk menyederhanakan development environment.

Konfigurasi Nginx, PHP-FPM, dan MariaDB dipisahkan berdasarkan service.

Cloudflare Tunnel tersedia sebagai opsi integrasi deployment.

Status implementasi dan fitur terbaru mengikuti kode pada branch aktif.

---

<div align="center">

### TechHire 2027

**Connecting Talent with Opportunity.**

*One platform. Better recruitment. Better opportunities.*

</div>
