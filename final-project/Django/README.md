# Django | Локальний запуск і перевірка в EKS

Образ побудовано на Python 3.12 і Alpine Linux 3.25. Контейнер запускає Gunicorn на порту 8000 від користувача з UID 10001. Статичні файли збираються під час створення образу.

## Локальне середовище

У каталозі Django створіть локальний файл командою `cp -n .env.example .env`. Задайте унікальні локальні значення DJANGO_SECRET_KEY і POSTGRES_PASSWORD. Використовуйте POSTGRES_HOST=db, POSTGRES_PORT=5432 та POSTGRES_SSLMODE=prefer. Переконайтеся, що DJANGO_ALLOWED_HOSTS містить localhost і 127.0.0.1. Не додавайте .env до Git.

```sh
docker compose up -d --build --wait
docker compose ps
curl -fsS http://127.0.0.1/healthz/
docker compose exec web python manage.py showmigrations --plan
docker compose down
```

Compose запускає PostgreSQL 16, очікує готовності бази й виконує міграції перед стартом Gunicorn. Nginx чекає на успішну HTTP-перевірку Django та слухає лише 127.0.0.1:80. Команда down залишає іменований том із даними. На Mac перевірено запуск трьох контейнерів, відповідь HTTP 200, відсутність незастосованих міграцій і виконання SELECT 1. Для linux/amd64 перевірено збірку та імпорт Django й psycopg.

## Перевірка в EKS

ConfigMap задає DJANGO_DEBUG, DJANGO_ALLOWED_HOSTS, POSTGRES_DB, POSTGRES_HOST, POSTGRES_PORT та POSTGRES_SSLMODE. Secret django-app-secret містить DJANGO_SECRET_KEY, POSTGRES_USER і POSTGRES_PASSWORD. Режим require шифрує з'єднання з RDS, але сам по собі не гарантує перевірки імені сервера та ланцюжка довіри.

Для підключення до RDS застосунок використовує окрему роль із правами USAGE та CREATE у схемі `django`. Для цієї ролі в базі `appdb` задано `search_path=django`. Завдання міграції бере параметри з тих самих ConfigMap і Secret, що й вебпроцес.

Після синхронізації запустіть `kubectl -n django port-forward svc/django-app 8000:80`. В іншій сесії перевірте HTTP, стан міграцій і запит до PostgreSQL.

```sh
curl -fsS http://127.0.0.1:8000/healthz/
kubectl -n django exec deploy/django-app -- python manage.py migrate --check
kubectl -n django exec deploy/django-app -- python manage.py shell -c 'from django.db import connection; c = connection.cursor(); c.execute("SELECT 1"); print(c.fetchone()[0])'
```

Маршрут /healthz/ повертає `{"status":"ok"}` без звернення до бази. Для підтвердження доступу до PostgreSQL остання команда має повернути 1.
