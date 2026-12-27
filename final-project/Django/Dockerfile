FROM python:3.12-alpine3.25

RUN apk upgrade --no-cache

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

WORKDIR /app

COPY requirements.txt .

RUN pip install --no-cache-dir -r requirements.txt

RUN addgroup -S -g 10001 django && \
    adduser -S -D -H -u 10001 -G django django

COPY --chown=django:django . .

RUN mkdir -p /app/staticfiles && \
    chown django:django /app/staticfiles

USER 10001:10001

RUN DJANGO_SECRET_KEY=build-only-placeholder \
    POSTGRES_DB=build \
    POSTGRES_USER=build \
    POSTGRES_PASSWORD=build \
    python manage.py collectstatic --noinput

EXPOSE 8000

CMD ["gunicorn", "config.wsgi:application", "--bind", "0.0.0.0:8000", "--workers", "2", "--threads", "2", "--timeout", "60", "--access-logfile", "-", "--error-logfile", "-"]
