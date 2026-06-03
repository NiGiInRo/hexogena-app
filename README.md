# Exogena

Herramienta SaaS para contadores colombianos que automatiza la generación de archivos de información exógena requeridos por la DIAN.

## Stack

- Ruby 3.2 / Rails 7.2
- PostgreSQL 15
- Hotwire (Turbo + Stimulus)
- Docker

## Requisitos

- Docker Desktop instalado y corriendo

## Levantar el proyecto

```bash
# 1. Clonar y entrar al directorio
cd exogena-app

# 2. Construir la imagen (solo la primera vez o al agregar gems)
docker compose build

# 3. Levantar los servicios
docker compose up
```

La app queda disponible en **http://localhost:3000**

La base de datos se crea automáticamente al iniciar (`db:prepare`).

## URLs disponibles

| URL | Descripción |
|-----|-------------|
| http://localhost:3000 | Página de inicio |

## Correr los tests

```bash
docker compose run --no-deps --rm rails bundle exec rspec
```

## Comandos útiles

```bash
# Bajar los servicios
docker compose down

# Ver logs en tiempo real
docker logs -f exogena-rails

# Abrir consola de Rails
docker compose run --no-deps --rm rails bundle exec rails console

# Correr migraciones
docker compose run --no-deps --rm rails bundle exec rails db:migrate
```
