# ---------- Build stage ----------
ARG NODE_VERSION=22-alpine
ARG NGINX_TAG=mainline-alpine3.22
FROM node:${NODE_VERSION} AS builder
WORKDIR /app

COPY package.json package-lock.json* pnpm-lock.yaml* yarn.lock* ./
RUN --mount=type=cache,target=/root/.npm npm ci
COPY . .
RUN npm run build

# ---------- Run stage ----------
FROM nginxinc/nginx-unprivileged:${NGINX_TAG} AS runner
USER nginx
WORKDIR /usr/share/nginx/html

COPY --chown=nginx:nginx --from=builder /app/dist ./
COPY --chown=nginx:nginx nginx.config /etc/nginx/nginx.conf

EXPOSE 8080
ENTRYPOINT ["nginx", "-c", "/etc/nginx/nginx.conf"]
CMD ["-g", "daemon off;"]
