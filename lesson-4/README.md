# Dockerized Django Project

DevOps Homework 4: Django, PostgreSQL and Nginx.

## Services

- Django with Python 3.12
- PostgreSQL 16
- Nginx reverse proxy
- Docker Compose

## Getting Started

1. Create the environment file:

   cp .env.example .env

2. Set your own secret key and database password in .env.

3. Build and start the containers:

   docker compose up -d --build

4. Open http://localhost in your browser.

## Verification

    docker compose ps
    curl -I http://localhost
    docker compose exec web python manage.py showmigrations

## Stop the Project

    docker compose down

Database data is persisted in the postgres_data volume.

This project uses the Django development server for educational purposes.
