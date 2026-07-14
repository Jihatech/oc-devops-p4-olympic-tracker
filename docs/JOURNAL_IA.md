# Journal de l'IA — olympic-tracker (Angular)

Ce document trace les tâches confiées à l'assistant IA (Claude Code), la revue humaine
effectuée et les correctifs appliqués, conformément aux exigences du parcours.

| Date | Tâche confiée à l'IA | Revue / Vérification | Correctif / Décision |
|---|---|---|---|
| 2026-07-13 | Rédiger le `Dockerfile` multi-stage (build Angular → image finale Nginx servant `dist/`). | Vérifié le dossier de sortie réel dans `angular.json` : `dist/olympic-games-starter`. Avec le builder `@angular/build:application` (Angular 20), les fichiers servis sont dans le **sous-dossier `browser/`**. | Chemin de copie corrigé en `dist/olympic-games-starter/browser` → `/app` (racine attendue par le `nginx.conf` fourni par OC). Image finale = 74 MB. |
| 2026-07-13 | Ajouter `.dockerignore` et `docker-compose.yml` (app sur http://localhost). | `docker compose up -d` puis `curl http://localhost/` → **HTTP 200**, `<title>Olympic Games App</title>`. Route profonde `/detail/1` → **200** (fallback SPA `try_files` OK). | Port `80:80` pour exposer directement sur http://localhost. |

## Exercice 2 — Script de tests + CI GitHub Actions

| Date | Tâche confiée à l'IA | Revue / Vérification | Correctif / Décision |
|---|---|---|---|
| 2026-07-13 | `run-tests.sh` (identique au repo Java) : détection Angular, `npm ci`, Karma headless, JUnit XML dans `test-results/`. | **Testé en local** avec **Edge** en `ChromeHeadless` (Chrome absent de la machine) : 5 tests SUCCESS, XML JUnit copié `reports/*.xml` → `test-results/`, exit 0. | En CI (`ubuntu-latest`) Chrome est préinstallé → le launcher `ChromeHeadless` fonctionne sans configuration. |
| 2026-07-13 | Workflow réutilisable + appelant (identiques au repo Java), `.releaserc.json` (sync `package.json`). | YAML + JSON validés. | Version synchronisée via `npm version ${nextRelease.version} --no-git-tag-version`. Image taguée en version sémantique + `latest` sur GHCR. |

## Points de vigilance retenus

- Le stage final ne contient **que** le résultat du build (aucune source, aucun `node_modules`).
- Node 20 utilisé dans le stage de build (aligné sur la version testée par OC), même si la machine de
  dev tourne en Node 25.
- `test-results/`, `reports/`, `coverage/` ajoutés au `.gitignore` (artefacts non versionnés).

### Résultat CI (2026-07-14, après push sur `main`)

- Pipeline **vert de bout en bout** : `test` ✅ (Karma/Chrome sur `ubuntu-latest`) → `build` ✅ → `release` ✅.
- **Release GitHub `1.0.0`** créée automatiquement + tag `1.0.0` + `CHANGELOG.md` généré.
- Version **synchronisée** : `package.json` → `"version": "1.0.0"`.
- Image poussée sur GHCR puis **re-testée localement** : `docker pull ghcr.io/jihatech/oc-devops-p4-olympic-tracker:1.0.0`
  → `docker run` → **HTTP 200**, `<title>Olympic Games App</title>`. Image publique = 74 MB.

## Exercice 3 — Kubernetes & Helm

| Date | Tâche confiée à l'IA | Revue / Vérification | Correctif / Décision |
|---|---|---|---|
| 2026-07-14 | Compléter le TODO `k8s/deployment-app.yaml` (image GHCR + imagePullSecrets). | Déployé sur **Minikube** : pod `Running`, front `HTTP 200`. | imagePullSecrets conservé mais **optionnel** (image GHCR publique). |
| 2026-07-14 | Chart `olympic-tracker-chart`, valeurs extraites (image/tag/replicas/port/resources). | `helm lint` OK, `--dry-run` conforme, `helm install` réel OK. | — |
| 2026-07-14 | Multi-env `dev`/`staging`. | dev = 1 replica, staging = **2 replicas** ; staging en **version sémantique 1.0.0**, dev en `latest`. | Différences documentées dans `docs/DEPLOIEMENT_K8S.md`. |
