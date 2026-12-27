# Stage 1: build aur test
FROM node:22 AS backend-builder
WORKDIR /app

COPY package*.json ./
RUN npm ci

COPY . .
RUN npx jest tests/unit --ci --forceExit

# Stage 2: run
FROM node:22-slim
WORKDIR /app
COPY --from=backend-builder /app .
COPY .env.docker .env

USER node
EXPOSE 8080
CMD ["node", "server.js"]
