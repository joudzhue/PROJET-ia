# FarmMind AI

> Badge CI a activer apres creation du depot GitHub :
>
> `[![CI](https://github.com/OWNER/REPOSITORY/actions/workflows/ci.yml/badge.svg)](https://github.com/OWNER/REPOSITORY/actions/workflows/ci.yml)`
>
> Remplacer `OWNER/REPOSITORY` par le chemin reel du depot GitHub.

FarmMind AI est un MVP de plateforme agricole intelligente. L'objectif est d'aider un agriculteur ou un conseiller agricole a gerer ses exploitations, suivre ses parcelles, consulter la meteo locale et lancer un diagnostic IA a partir d'une image de plante.

Le projet est structure comme un produit startup : backend securise, application Flutter, microservice IA separe, base PostgreSQL, documentation API Swagger et orchestration Docker.

## Stack technique

- Frontend Mobile/Web : Flutter
- Backend : Spring Boot 3, Java 21
- Intelligence artificielle : Python FastAPI, PyTorch
- Base de donnees : PostgreSQL
- Authentification : JWT
- API : REST
- Documentation API : Swagger / OpenAPI
- Conteneurisation : Docker Compose
- Versioning : Git

## Architecture

```text
FarmMind-AI/
|-- backend/      Spring Boot API, securite JWT, logique metier, PostgreSQL
|-- mobile/       Application Flutter
|-- ai-service/   Service FastAPI pour le diagnostic IA
|-- database/     Ressources base de donnees
|-- docs/         Documentation technique et demonstration
|-- docker-compose.yml
|-- .env.example
|-- README.md
```

### Backend

Le backend Spring Boot expose les APIs REST principales :

- authentification
- utilisateur connecte
- exploitations
- parcelles
- diagnostics
- meteo
- stockage local des images de diagnostic
- appel au service IA FastAPI

Architecture interne :

```text
controller/
service/
repository/
entity/
dto/
mapper/
config/
security/
exception/
```

### Mobile

L'application Flutter consomme les APIs backend avec Dio, gere l'etat avec Riverpod et stocke le JWT avec `flutter_secure_storage`.

Modules principaux :

- Authentification
- Dashboard
- Exploitations
- Parcelles
- Diagnostic IA
- Historique des diagnostics
- Meteo

### AI Service

Le service IA FastAPI expose :

```text
GET  /
POST /api/predict
```

Il recoit une image en `multipart/form-data` et retourne :

- maladie detectee
- niveau de confiance
- description
- traitement recommande

## Fonctionnalites MVP

### Authentification

- Inscription
- Connexion
- JWT
- Recuperation de l'utilisateur connecte

### Exploitations

- Liste des exploitations
- Creation
- Modification
- Suppression
- Association automatique a l'utilisateur connecte
- Coordonnees latitude/longitude pour la meteo

### Parcelles

- Liste des parcelles
- Liste des parcelles par exploitation
- Creation
- Modification
- Suppression
- Association a une exploitation

### Diagnostic IA

- Selection d'une parcelle
- Selection ou prise de photo
- Envoi de l'image au backend
- Appel du service IA FastAPI
- Sauvegarde du diagnostic en PostgreSQL
- Sauvegarde de l'image dans `uploads/diagnoses/`
- Affichage du resultat
- Historique avec miniature, date, parcelle et confiance

### Meteo

- Recuperation meteo via OpenWeatherMap
- Temperature
- Humidite
- Vent
- Pluie
- Description
- Icone meteo
- Sauvegarde en PostgreSQL
- Affichage sur le Dashboard

### Documentation API

Swagger est disponible pour tester les endpoints :

```text
http://localhost:8080/swagger-ui.html
```

## Lancement avec Docker

### 1. Preparer l'environnement

Depuis la racine du projet :

```cmd
copy .env.example .env
```

Modifier `.env` et renseigner au minimum :

```text
OPENWEATHER_API_KEY=votre_cle_openweathermap
JWT_SECRET=une_cle_longue_et_secrete
```

### 2. Lancer les services serveur

```cmd
docker compose up --build
```

Services lances :

```text
PostgreSQL          localhost:5432
Backend Spring Boot http://localhost:8080
Swagger API         http://localhost:8080/swagger-ui.html
AI Service FastAPI  http://localhost:8000
```

### 3. Lancer Flutter

Dans un autre terminal :

```cmd
cd mobile
flutter run -d chrome
```

## Lancement manuel sans Docker

### Backend

```cmd
cd backend
set OPENWEATHER_API_KEY=votre_cle_openweathermap
mvnw.cmd spring-boot:run
```

### AI Service

```cmd
cd ai-service
uvicorn app.main:app --reload
```

### Mobile

```cmd
cd mobile
flutter run -d chrome
```

## Liens utiles

- Application Flutter Web : URL affichee par `flutter run -d chrome`
- Backend : `http://localhost:8080`
- Swagger : `http://localhost:8080/swagger-ui.html`
- OpenAPI JSON : `http://localhost:8080/v3/api-docs`
- AI Service : `http://localhost:8000`
- Prediction IA : `POST http://localhost:8000/api/predict`

## Documentation disponible

- `docs/docker.md` : lancement Docker
- `docs/demo.md` : scenario de demonstration MVP
- `README.md` : presentation generale du projet

## Variables d'environnement principales

```text
POSTGRES_DB
POSTGRES_USER
POSTGRES_PASSWORD
DATABASE_URL
DATABASE_USERNAME
DATABASE_PASSWORD
JWT_SECRET
JWT_EXPIRATION_MS
OPENWEATHER_API_KEY
AI_SERVICE_PREDICT_URL
UPLOADS_DIR
DIAGNOSIS_IMAGES_DIR
```

Un exemple est fourni dans :

```text
.env.example
```

## Validation technique

Une CI GitHub Actions est fournie dans :

```text
.github/workflows/ci.yml
```

Elle s'execute a chaque `push` et chaque `pull request`.

Controles automatises :

- Backend : Java 21, `mvnw.cmd compile`, `mvnw.cmd test`
- Flutter : Flutter stable, `flutter pub get`, `flutter analyze`, `flutter test`
- AI Service : Python 3.12, dependances de test, `python -m compileall app`, `pytest`
- Docker : `docker compose config`, build des images `backend` et `ai-service`

La CI utilise uniquement des variables factices pour les tests et ne contient aucun secret reel.

Commandes locales equivalentes :

```cmd
cd backend
mvnw.cmd compile
mvnw.cmd test
```

```cmd
cd mobile
flutter pub get
flutter analyze
flutter test
```

```cmd
cd ai-service
pip install -r requirements.txt
pip install -r requirements-test.txt
python -m compileall app
pytest
```

```cmd
docker compose config
docker compose build backend
docker compose build ai-service
```

## Limites actuelles du MVP

- Le modele IA est fonctionnel pour un MVP, mais doit etre reentraine sur GPU avec un dataset plus large pour viser une qualite production.
- Le diagnostic IA ne remplace pas l'avis d'un expert agricole.
- Le stockage des images est local via volume Docker, pas encore sur un service cloud.
- Il n'y a pas encore de refresh token JWT.
- Les roles utilisateurs ne sont pas encore implementes.
- Les tests automatises backend/mobile doivent etre renforces.
- La meteo depend d'une cle OpenWeatherMap valide.
- Le mode Flutter Web est utilise pour la demo, meme si l'architecture reste compatible mobile.

## Roadmap suggeree

- Ajouter tests unitaires et tests d'integration
- Ajouter roles et permissions
- Ajouter refresh token
- Ajouter stockage cloud des images
- Ameliorer le modele IA via entrainement GPU
- Etendre la CI vers un deploiement CD
- Ajouter monitoring et logs structures
- Ajouter export de rapports de diagnostic

## Statut

FarmMind AI est un MVP fonctionnel pret pour demonstration technique :

- backend compile
- Swagger disponible
- Docker Compose operationnel
- Flutter connecte au backend
- diagnostic IA integre
- meteo integree
- images de diagnostic sauvegardees
