# Demonstration MVP - FarmMind AI

Ce document sert de guide rapide pour presenter le MVP FarmMind AI.

## Prerequis

- Docker Desktop demarre
- Flutter stable installe
- Chrome installe
- Une cle OpenWeatherMap gratuite pour la meteo
- Le projet disponible dans :

```text
C:\Users\hp\Desktop\FarmMind-AI
```

## Commandes de lancement

### 1. Lancer les services serveur

Depuis la racine du projet :

```cmd
cd C:\Users\hp\Desktop\FarmMind-AI
copy .env.example .env
docker compose up --build
```

Si `.env` existe deja, ne pas relancer `copy`. Modifier plutot `.env` et renseigner :

```text
OPENWEATHER_API_KEY=votre_cle_openweathermap
```

Services disponibles :

```text
Backend Spring Boot : http://localhost:8080
Swagger API         : http://localhost:8080/swagger-ui.html
AI Service FastAPI  : http://localhost:8000
PostgreSQL          : localhost:5432
```

### 2. Lancer Flutter Web

Dans un deuxieme terminal :

```cmd
cd C:\Users\hp\Desktop\FarmMind-AI\mobile
flutter run -d chrome
```

## Comptes de test

Compte cree pendant les tests API :

```text
Email    : swagger.tester@farmmind.local
Password : Password123!
```

Compte utilise pendant les tests manuels :

```text
Email    : youssef@gmail.com
Password : selon le mot de passe cree dans l'application
```

Si la base Docker est neuve, creer un nouveau compte depuis l'ecran Inscription.

## Scenario de demonstration

### 1. Ouverture de l'application

Ouvrir l'application Flutter dans Chrome via la commande :

```cmd
flutter run -d chrome
```

Presenter rapidement FarmMind AI comme une plateforme d'aide agricole avec :

- gestion des exploitations
- gestion des parcelles
- diagnostic IA par image
- historique des diagnostics
- meteo par exploitation

### 2. Authentification

Depuis l'application :

1. Creer un compte ou se connecter.
2. Verifier l'arrivee sur le Dashboard.

Dans Swagger, l'authentification peut aussi etre testee avec :

```text
POST /api/auth/register
POST /api/auth/login
GET  /api/users/me
```

### 3. Creation d'une exploitation

Dans Flutter :

1. Aller dans Exploitations.
2. Ajouter une exploitation.
3. Renseigner :

```text
Nom          : Ferme Rabat
Localisation : Rabat
Latitude     : 33.5731
Longitude    : -7.5898
```

Les coordonnees sont importantes pour la meteo.

### 4. Creation d'une parcelle

Depuis le detail d'une exploitation :

1. Cliquer sur Gerer les parcelles.
2. Ajouter une parcelle.
3. Exemple :

```text
Nom      : Parcelle tomate
Surface  : 2.5
Culture  : Tomate
```

### 5. Dashboard

Retourner au Dashboard et montrer :

- nombre d'exploitations
- nombre de parcelles
- nombre de diagnostics
- carte meteo

Cliquer sur le bouton d'actualisation de la carte meteo si necessaire.

### 6. Diagnostic IA

Dans Diagnostic IA :

1. Selectionner une parcelle.
2. Choisir une image depuis la galerie.
3. Cliquer sur Analyser l'image.
4. Montrer le resultat :

```text
Maladie detectee
Confiance
Description
Traitement recommande
Image analysee
Date du diagnostic
```

### 7. Historique

Revenir sur Diagnostic IA et montrer :

- les diagnostics sauvegardes
- les miniatures d'image
- la confiance
- la parcelle
- la date

Cliquer sur un historique pour rouvrir le resultat.

### 8. Swagger API

Ouvrir :

```text
http://localhost:8080/swagger-ui.html
```

Montrer les groupes :

- `auth-controller`
- `user-controller`
- `farm-controller`
- `field-controller`
- `diagnosis-controller`
- `weather-controller`

Tester rapidement :

```text
POST /api/auth/login
GET  /api/users/me
GET  /api/farms
GET  /api/diagnoses
```

Pour les endpoints proteges, utiliser le bouton `Authorize` avec le JWT retourne par le login.

## Endpoints importants

### Auth

```text
POST /api/auth/register
POST /api/auth/login
GET  /api/users/me
```

### Exploitations

```text
GET    /api/farms
GET    /api/farms/{id}
POST   /api/farms
PUT    /api/farms/{id}
DELETE /api/farms/{id}
```

### Parcelles

```text
GET    /api/fields
GET    /api/fields/{id}
GET    /api/farms/{farmId}/fields
POST   /api/farms/{farmId}/fields
PUT    /api/fields/{id}
DELETE /api/fields/{id}
```

### Diagnostics

```text
GET    /api/diagnoses
GET    /api/diagnoses/{id}
GET    /api/fields/{fieldId}/diagnoses
POST   /api/fields/{fieldId}/diagnoses/analyze
DELETE /api/diagnoses/{id}
```

### Meteo

```text
GET  /api/farms/{farmId}/weather
POST /api/farms/{farmId}/weather/refresh
```

### Service IA

```text
GET  /
POST /api/predict
```

## Liens utiles

```text
Application Flutter Web : URL affichee par flutter run
Swagger API             : http://localhost:8080/swagger-ui.html
OpenAPI JSON            : http://localhost:8080/v3/api-docs
AI Service              : http://localhost:8000
AI Prediction           : http://localhost:8000/api/predict
```

## Limites actuelles du MVP

- Le modele IA est encore un modele MVP et doit etre reentraine sur GPU pour une meilleure precision.
- Le diagnostic IA ne remplace pas l'avis d'un agronome.
- La meteo depend d'une cle OpenWeatherMap valide.
- Le stockage des images est local via volume Docker, pas encore cloud.
- Il n'y a pas encore de refresh token JWT.
- Les roles utilisateurs ne sont pas encore implementes.
- Les tests automatises doivent encore etre renforces.
- Flutter Web est utilise pour la demonstration, meme si l'architecture mobile Flutter est deja en place.

## Arret de la demonstration

Arreter Docker :

```cmd
Ctrl + C
docker compose down
```

Arreter Flutter :

```cmd
Ctrl + C
```
