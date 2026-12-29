# Stage 1: React build
FROM node:22 AS frontend-builder
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY . .
# empty = the browser calls /api on the same address, and Nginx forwards it
ENV VITE_API_PATH=""
RUN npm run build

# Stage 2: serve with Nginx
FROM nginx:stable-alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=frontend-builder /app/dist /usr/share/nginx/html
EXPOSE 80
