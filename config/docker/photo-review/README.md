# Photo Review Docker Compose

Source: `/home/raditya/photo-review-laravel-vue/docker-compose.prod.yml`

Services:
- **web** (nginx:alpine) — port 8081 → 80
- **app** (fotoapp-prod:latest) — php-fpm port 9000 (internal)
- **db** (mysql:8.0) — port 3306, 33060 (internal)

Volumes:
- `./docker/nginx/conf.d:/etc/nginx/conf.d`
- `db-data:/var/lib/mysql`
- `./src:/var/www/html` (app)

Networks:
- `photo-review-network` (bridge)
