# The Yellow Frame (movie_manager)

## Numéro de déploiement — OBLIGATOIRE

- À **chaque** modification du code de l'app, incrémenter `kDeployVersion` de 1 dans
  `lib/core/config/app_version.dart`, dans la même passe que le changement, sans attendre
  qu'on le demande.
- Une seule incrémentation par lot de changements livrés ensemble.

## Commit conventions

- Messages en français : `fix : …` / `feat : …`, suivis du numéro de déploiement `(vNNN)`,
  ex. `fix : filtre saga vide pour les films importés (v114)`.
- Corps en liste à puces expliquant le pourquoi.
