FROM node:24-slim@sha256:115c0283a4266dd3efe6c0cd3841738842d8fd66fb8b4fd2eebbaee2ff7d27b8 AS base

FROM base AS deps
WORKDIR /usr/local/src/image-actions
COPY package.json package-lock.json ./
# devDependencies (prettier, oxlint) are ~30MB and unused at runtime.
RUN npm ci --omit=dev

FROM base

RUN apt-get update && \
    apt-get install -y --no-install-recommends zopfli=1.0.3-1 && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /usr/local/src/image-actions

# package.json must be present at runtime for "type": "module" to take effect.
COPY package.json ./
COPY --from=deps /usr/local/src/image-actions/node_modules ./node_modules
COPY index.js ./

ENTRYPOINT ["node", "/usr/local/src/image-actions/index.js"]
