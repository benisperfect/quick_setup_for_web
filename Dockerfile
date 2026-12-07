# syntax=docker/dockerfile:1

FROM node:24-slim AS base
ENV PNPM_HOME="/pnpm"
ENV PATH="$PNPM_HOME/bin:$PNPM_HOME:$PATH"
ENV NODE_ENV=production
RUN corepack enable && corepack prepare pnpm@12.5.1 --activate
WORKDIR /app

FROM base AS pruner
ARG APP_NAME=web
RUN pnpm add -g turbo@^2
COPY . .
RUN turbo prune @repo/${APP_NAME} --docker

FROM base AS installer
COPY --from=pruner /app/out/json/ .
COPY --from=pruner /app/out/pnpm-lock.yaml ./
RUN --mount=type=cache,id=pnpm-store,target=/pnpm/store \
    pnpm install --frozen-lockfile

FROM base AS builder
ARG APP_NAME=web
COPY --from=installer /app/ .
COPY --from=pruner /app/out/full/ .
RUN --mount=type=cache,id=pnpm-store,target=/pnpm/store \
    pnpm run build --filter=@repo/${APP_NAME}...

FROM node:24-slim AS runner
ENV PNPM_HOME="/pnpm"
ENV PATH="$PNPM_HOME/bin:$PNPM_HOME:$PATH"
ENV NODE_ENV=production
RUN corepack enable && corepack prepare pnpm@12.5.1 --activate
WORKDIR /app
ARG APP_NAME=web
ENV APP_NAME=${APP_NAME}
ENV HOSTNAME=0.0.0.0
ENV PORT=3000
COPY --from=builder /app/ .
RUN --mount=type=cache,id=pnpm-store,target=/pnpm/store \
    pnpm prune --prod --no-optional --ignore-scripts

EXPOSE 3000

CMD ["sh", "-c", "exec node apps/${APP_NAME}/.output/server/index.mjs"]
