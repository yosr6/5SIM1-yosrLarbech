# ============================================================
# Dockerfile – Frontend Angular
# Build multi-stage : Node pour builder, Nginx pour servir
# ============================================================

# ---- Stage 1 : Build Angular ----
FROM node:20-alpine AS builder
WORKDIR /app

# Copie du package.json (cache npm)
COPY package*.json ./
RUN npm ci --legacy-peer-deps

# Copie du code source
COPY . .

# Build de production
RUN npm run build -- --configuration=production

# ---- Stage 2 : Serveur Nginx ----
FROM nginx:alpine
WORKDIR /usr/share/nginx/html

LABEL maintainer="ESPRIT DevOps"
LABEL project="AppGestionDesProjets-Frontend"
LABEL version="1.0.0"

# Copie du build Angular dans Nginx
COPY --from=builder /app/dist/frontend/browser .

# Configuration Nginx pour SPA (Single Page Application)
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80

HEALTHCHECK --interval=30s --timeout=5s \
  CMD wget -qO- http://localhost:80 || exit 1

CMD ["nginx", "-g", "daemon off;"]
