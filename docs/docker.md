# Lancement Docker

Ce guide lance la partie serveur de FarmMind AI avec Docker Compose :

- PostgreSQL
- Backend Spring Boot
- Service IA FastAPI

## Prerequis

- Docker Desktop installe et demarre
- Une cle OpenWeatherMap si la meteo doit etre active

## Configuration

Copier le fichier d'exemple :

```cmd
copy .env.example .env
```

Modifier `.env` si necessaire, surtout :

```text
OPENWEATHER_API_KEY=put_your_openweathermap_key_here
JWT_SECRET=farmmind-ai-change-this-secret-in-production
```

## Lancer les services

Depuis la racine du projet :

```cmd
docker compose up --build
```

Endpoints disponibles :

```text
Backend API: http://localhost:8080
Swagger:     http://localhost:8080/swagger-ui.html
AI Service:  http://localhost:8000
PostgreSQL:  localhost:5432
```

## Arreter les services

```cmd
docker compose down
```

## Supprimer aussi les donnees

Attention : cette commande supprime la base PostgreSQL et les uploads Docker.

```cmd
docker compose down -v
```

## Volumes

Docker Compose cree deux volumes persistants :

- `postgres_data` : donnees PostgreSQL
- `backend_uploads` : images de diagnostic sauvegardees par le backend
