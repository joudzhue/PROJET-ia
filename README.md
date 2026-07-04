# FarmMind AI

FarmMind AI est une plateforme professionnelle orientee startup, concue autour d'une architecture modulaire separant clairement les responsabilites frontend, backend, intelligence artificielle, base de donnees et documentation.

## Structure du projet

```text
FarmMind-AI/
├── backend/
├── mobile/
├── ai-service/
├── database/
├── docs/
└── README.md
```

## Role des dossiers

### `backend/`

Contient le backend principal de la plateforme, prevu avec Spring Boot 3 et Java 21. Ce module exposera les API REST, gerera l'authentification JWT, les regles metier, la communication avec PostgreSQL et l'orchestration des services internes.

### `mobile/`

Contient l'application mobile Flutter. Ce module sera responsable de l'interface utilisateur, de l'experience mobile, de la consommation des API REST et de la gestion des parcours utilisateurs.

### `ai-service/`

Contient le service d'intelligence artificielle, prevu avec Python FastAPI. Ce service sera separe du backend principal afin d'isoler les traitements IA, les modeles, les pipelines de prediction et les integrations futures.

### `database/`

Contient les ressources liees a PostgreSQL : schemas, migrations, scripts d'initialisation, donnees de reference et documentation technique de la base de donnees.

### `docs/`

Contient la documentation du projet : architecture, decisions techniques, specification des API, parcours fonctionnels, guides de deploiement et documents de presentation produit.

## Principes d'architecture

- Separation claire des responsabilites par domaine technique.
- Backend, mobile et service IA deployables independamment.
- Communication entre services via API REST.
- Authentification basee sur JWT.
- Base de donnees relationnelle PostgreSQL.
- Structure adaptee a une evolution progressive vers un produit professionnel.
