# syntax=docker/dockerfile:1
FROM node:26.15.0-alpine3.24@sha256:5ad993aa6dbdfde1ee44f2e9d3cfba127e9985815965d4269b7ade77b54a8392

WORKDIR /app

COPY package.json package-lock.json ./

RUN --mount=type=cache,target=/root/.npm,sharing=locked \
    --mount=type=secret,id=proxy_ca \
    if [ -f /run/secrets/proxy_ca ]; then export NODE_EXTRA_CA_CERTS=/run/secrets/proxy_ca; fi && \
    npm install --global "$(node -p 'require("./package.json").packageManager')" && \
    npm ci --omit=dev

COPY src ./src
COPY config ./config

RUN addgroup -g 1001 -S nodejs && \
    adduser -S -G nodejs -u 1001 nodejs && \
    mkdir logs && chown nodejs:nodejs logs

USER nodejs
CMD ["node", "src/index.js"]
