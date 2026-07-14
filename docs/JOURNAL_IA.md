# Journal de l'IA — olympic-tracker (Angular)

Ce document trace les tâches confiées à l'assistant IA (Claude Code), la revue humaine
effectuée et les correctifs appliqués, conformément aux exigences du parcours.

| Date | Tâche confiée à l'IA | Revue / Vérification | Correctif / Décision |
|---|---|---|---|
| 2026-07-13 | Rédiger le `Dockerfile` multi-stage (build Angular → image finale Nginx servant `dist/`). | Vérifié le dossier de sortie réel dans `angular.json` : `dist/olympic-games-starter`. Avec le builder `@angular/build:application` (Angular 20), les fichiers servis sont dans le **sous-dossier `browser/`**. | Chemin de copie corrigé en `dist/olympic-games-starter/browser` → `/app` (racine attendue par le `nginx.conf` fourni par OC). Image finale = 74 MB. |
| 2026-07-13 | Ajouter `.dockerignore` et `docker-compose.yml` (app sur http://localhost). | `docker compose up -d` puis `curl http://localhost/` → **HTTP 200**, `<title>Olympic Games App</title>`. Route profonde `/detail/1` → **200** (fallback SPA `try_files` OK). | Port `80:80` pour exposer directement sur http://localhost. |

## Points de vigilance retenus

- Le stage final ne contient **que** le résultat du build (aucune source, aucun `node_modules`).
- Node 20 utilisé dans le stage de build (aligné sur la version testée par OC), même si la machine de
  dev tourne en Node 25.
