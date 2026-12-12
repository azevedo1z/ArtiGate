FROM node:22-bookworm-slim AS build
WORKDIR /app
RUN apt-get update \
    && apt-get install -y --no-install-recommends openssl \
    && rm -rf /var/lib/apt/lists/*

COPY package.json package-lock.json ./
COPY backend-api/package.json backend-api/package.json
COPY frontend/package.json frontend/package.json
COPY backend-api-e2e/package.json backend-api-e2e/package.json
COPY packages/ packages/
RUN npm ci

COPY . .
RUN npx prisma generate
RUN npx nx build backend-api --configuration=production
RUN cp -a node_modules/.prisma /tmp/prisma-client \
    && npm prune --omit=dev \
    && mkdir -p node_modules/.prisma \
    && cp -a /tmp/prisma-client/. node_modules/.prisma/

FROM node:22-bookworm-slim AS runtime
ENV NODE_ENV=production
WORKDIR /app
RUN apt-get update \
    && apt-get install -y --no-install-recommends openssl \
    && rm -rf /var/lib/apt/lists/*

COPY --from=build --chown=node:node /app/node_modules ./node_modules
COPY --from=build --chown=node:node /app/backend-api/dist ./backend-api/dist
RUN mkdir -p /app/uploads/articles && chown -R node:node /app/uploads

USER node
EXPOSE 3000
# The API has no health route, so this checks that the port accepts connections.
HEALTHCHECK --interval=30s --timeout=5s --start-period=30s --retries=3 \
    CMD node -e "require('net').connect(process.env.PORT || 3000, '127.0.0.1').on('connect', () => process.exit(0)).on('error', () => process.exit(1))"
CMD ["node", "backend-api/dist/main.js"]
