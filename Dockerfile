# ---------- Stage 1: Build del Frontend ----------
FROM node:18-alpine AS frontend-build

WORKDIR /app/frontend

# Copiar e instalar dependencias del frontend
COPY frontend/package.json frontend/package-lock.json* ./
RUN npm install --silent

# Copiar código fuente y compilar con Vite
COPY frontend/ ./
ENV VITE_API_URL=/api
RUN npm run build -- --outDir /app/public


# ---------- Stage 2: Imagen de Producción ----------
FROM node:18-alpine AS production

RUN apk add --no-cache dumb-init

WORKDIR /app

# Copiar e instalar dependencias de producción del backend
COPY package.json package-lock.json* ./
RUN npm ci --omit=dev --silent || npm install --omit=dev --silent

# Copiar código fuente del backend
COPY server.js ./
COPY src/ ./src/
COPY config/ ./config/
COPY database/ ./database/

# Copiar frontend compilado desde Stage 1
COPY --from=frontend-build /app/public ./public/

ENV NODE_ENV=production
EXPOSE 3000

ENTRYPOINT ["dumb-init", "--"]
CMD ["node", "server.js"]