FROM node:22-bookworm-slim AS base
WORKDIR /app
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates openssl \
    && rm -rf /var/lib/apt/lists/*
ENV NEXT_TELEMETRY_DISABLED=1

FROM base AS deps
COPY package.json package-lock.json ./
RUN npm ci

# Explicit one-off migration image; not part of the standalone runner.
FROM deps AS migrate
COPY prisma ./prisma
USER node
CMD ["./node_modules/.bin/prisma", "migrate", "deploy"]

FROM base AS build
COPY --from=deps /app/node_modules ./node_modules
COPY . .
RUN ./node_modules/.bin/prisma generate

# Next.js inlines NEXT_PUBLIC_* values. Never pass server secrets as build args.
ARG NEXT_PUBLIC_SUPABASE_URL
ARG NEXT_PUBLIC_SUPABASE_ANON_KEY
ARG NEXT_PUBLIC_BANK_NAME
ARG NEXT_PUBLIC_ACCOUNT_NUMBER
ARG NEXT_PUBLIC_ACCOUNT_HOLDER
ARG NEXT_PUBLIC_REGISTRATION_FEE
RUN : "${NEXT_PUBLIC_SUPABASE_URL:?Set the public Supabase URL}" \
      "${NEXT_PUBLIC_SUPABASE_ANON_KEY:?Set the public Supabase anon key}" \
    && npm run build

FROM base AS runner
ENV NODE_ENV=production \
    HOSTNAME=0.0.0.0 \
    PORT=3000

COPY --from=build --chown=node:node /app/.next/standalone ./
COPY --from=build --chown=node:node /app/.next/static ./.next/static
COPY --from=build --chown=node:node /app/public ./public
RUN mkdir -p .next/cache && chown node:node .next/cache

USER node
# Check that standalone tracing included Prisma Client and its native engine.
RUN node -e 'require("@prisma/client"); require(process.argv[1])' \
    ./node_modules/.prisma/client/libquery_engine-*.so.node

EXPOSE 3000
CMD ["node", "server.js"]
