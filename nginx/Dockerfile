# Stage 1: Build frontend Vite assets reproducibly from lockfile
FROM node:22-alpine AS assets-builder
WORKDIR /app
COPY src/package.json src/package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY src/vite.config.js src/tailwind.config.js src/postcss.config.js ./
COPY src/resources ./resources
COPY src/public ./public
RUN npm run build

# Stage 2: Production Nginx image
FROM nginx:stable-alpine

ENV TZ="Asia/Jakarta"

RUN apk add --no-cache tzdata

COPY nginx/default.conf /etc/nginx/conf.d/default.conf
COPY --from=assets-builder /app/public /var/www/html/public

# Symlink public/storage -> shared storage_data volume mount (/var/www/html/storage/app/public)
RUN mkdir -p /var/www/html/storage/app/public \
    && rm -rf /var/www/html/public/storage \
    && ln -s /var/www/html/storage/app/public /var/www/html/public/storage
