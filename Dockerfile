# syntax=docker/dockerfile:1

# ---------- Stage 1 : build Angular ----------
FROM node:20-alpine AS build
WORKDIR /app

# Installation des dépendances (couche cachée tant que les manifestes ne changent pas)
COPY package.json package-lock.json ./
RUN npm ci

# Build de production (sortie : dist/olympic-games-starter/browser)
COPY . .
RUN npm run build

# ---------- Stage 2 : image finale Nginx ----------
FROM nginx:1.27-alpine

# Configuration Nginx fournie par OpenClassrooms (racine applicative = /app)
COPY nginx/nginx.conf /etc/nginx/nginx.conf

# On ne copie QUE le résultat du build (pas les sources ni node_modules)
COPY --from=build /app/dist/olympic-games-starter/browser /app

EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
