FROM node:22-alpine

WORKDIR /app

# Copy workspace manifests first for fast Docker layer caching
COPY package.json ./
COPY shared/package.json ./shared/
COPY server/package.json ./server/

# Install only shared + server dependencies (skip mobile Expo packages)
RUN npm install --workspace=shared --workspace=server --omit=dev

# Copy shared engine, server source, and TypeScript loader
COPY shared ./shared
COPY server ./server
COPY scripts/ts-loader.mjs ./scripts/ts-loader.mjs

# Ensure writable data directory for Hugging Face Spaces (runs as UID 1000)
RUN mkdir -p /app/server/data && chmod -R 777 /app/server/data

# Hugging Face Spaces expects port 7860 by default
ENV PORT=7860
ENV NODE_ENV=production
ENV CORS_ORIGIN=*

EXPOSE 7860

CMD ["node", "--no-warnings", "--experimental-strip-types", "--loader", "./scripts/ts-loader.mjs", "server/src/server.ts"]
