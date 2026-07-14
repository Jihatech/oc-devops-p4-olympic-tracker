# Olympic Participation Tracker

> ## 🏭 Industrialisation DevOps — Projet 4 OpenClassrooms
>
> **GitHub autorisé par le mentor** en remplacement de GitLab (GitHub Actions + GHCR + semantic-release).
> Dépôt : `Jihatech/oc-devops-p4-olympic-tracker`.

### Stack & prérequis
Angular 20 · Node 20+ · npm · Nginx · Docker.

### Lancement local
```bash
npm ci
npm start                   # dev server sur http://localhost:4200
# ou via Docker :
docker compose up -d        # app sur http://localhost (Nginx)
```

### Conteneurisation (Exercice 1)
- `Dockerfile` **multi-stage** : build Angular (`node:20`) → image finale **Nginx** servant
  `dist/olympic-games-starter/browser`. `.dockerignore` fourni.
- `docker-compose.yml` : app sur **http://localhost**.

### Tests (Exercice 2)
```bash
./run-tests.sh   # auto-détection, tests Karma headless, rapport JUnit XML dans test-results/
```

### CI/CD — GitHub Actions (Exercice 2)
- Workflow **réutilisable** `.github/workflows/ci-reusable.yml` (`workflow_call`) appelé par `ci.yml`
  (sur `push` et `pull_request`), identique au repo back et auto-adapté par détection Java/Angular.
- **test** : `run-tests.sh` → rapport JUnit intégré + artefact + cache npm.
- **build** : image poussée sur **GHCR** `ghcr.io/jihatech/oc-devops-p4-olympic-tracker`, tag `branche-sha`.
- **release** : **semantic-release** (auto sur push `main`) → release GitHub + `CHANGELOG.md`,
  image taguée en **version sémantique**, version synchronisée dans `package.json`.

### Déploiement Kubernetes & Helm (Exercice 3)
Voir **[docs/DEPLOIEMENT_K8S.md](docs/DEPLOIEMENT_K8S.md)** : manifeste `k8s/`, chart
`helm/olympic-tracker-chart/`, environnements `dev`/`staging`.

### Journal de l'IA
Voir **[docs/JOURNAL_IA.md](docs/JOURNAL_IA.md)**.

---

## Context

The **Olympic Participation Tracker** is an application designed to record and analyze countries' participation in the Olympic Games. It provides statistics on medals obtained by each country, helping users gain insights into historical performance. Although the application is currently in its early development stages, we aim to create a robust and user-friendly tool for Olympic enthusiasts.

## Technical Context

The application is built using **Angular 14.1** and relies on **npm** for package management. Angular offers a powerful framework for creating dynamic web applications, and npm simplifies the process of managing dependencies and scripts.

Summary:

- **NodeJS**: Tested with version 20.11.0
- **NPM**: Tested with version 10.2.4
- **NGINX**: Tested with version 1.27

## Getting Started

### Install dependencies

Run `npm i` in local development to install NodeJS dependencies. If you are installing the app on a CI environment prefer to use `npm ci`. you can also change npm cache directory to your working directory as following

```bash
npm ci --cache .npm --prefer-offline
```

## Development server

Run `ng serve` for a dev server. Navigate to `http://localhost:4200/`. The application will automatically reload if you change any of the source files.

### Build

Run `npm run build` to build the project. The build artifacts will be stored in the `dist/` directory.

### Test

To run tests and ensure the application's functionality, use the following command:

```bash
npm test
```

Our test suite covers critical components, ensuring stability and reliability.

### Packaging

To package the application for distribution, run:

```bash
npm pack
```

This will create a distributable package containing the compiled code and necessary assets.

### Deploy on nginx

To deploy application on nginx web server with docker you can use nginx config located in the `nginx` folder. This one configure the root application folder in the `/app` folder.

After building the app copy the `dist/olympic-games-starter` folder to the root application folder in the docker image.

### Publishing to GitLab Registry

To publish the application to a GitLab registry, follow these steps:

1. **Change Application Scope**:
   - Change the application scope for your new gitlab group. For example, if your repository url is `https://gitlab.com/your-gitlab-group-slug/olympic-games-starter` change the application name to `@your-gitlab-group-slug/olympic-games-starter`
   ```json
   {
      "name": "@your-gitlab-group-slug/olympic-games-starter",
      ...
   }
   ```
2. To publish, you need to create a file named `.npmrc` with the following content :

   ```ini
   @your-gitlab-group-slug:registry=https://gitlab.com/api/v4/projects/${GITLAB_PROJECT_ID}/packages/npm/
   //gitlab.com/api/v4/projects/${GITLAB_PROJECT_ID}/packages/npm/:_authToken="${GITLAB_TOKEN}"
   ```

3. **Set Environment Variables**:
   - Ensure that the following environment variables are specified:
     - `GITLAB_PROJECT_ID`: The ID of your GitLab project.
     - `GITLAB_TOKEN`: Your GitLab deploy token.
4. **Execute the Publish Command**:
   ```bash
   npm publish
   ```
   This will publish the package to your GitLab registry.
