# OpenArchFlow (github.com/dmux/OpenArchFlow) — Next.js 16 (pnpm).
# Desenho NL -> diagrama AWS -> Terraform -> deploy no Ministack.
FROM node:22-bookworm-slim

ARG OPENARCHFLOW_REPO=https://github.com/dmux/OpenArchFlow.git
ARG OPENARCHFLOW_REF=main

RUN apt-get update && apt-get install -y --no-install-recommends git ca-certificates \
    && rm -rf /var/lib/apt/lists/* \
    && corepack enable

WORKDIR /app
RUN git clone --depth 1 --branch "${OPENARCHFLOW_REF}" "${OPENARCHFLOW_REPO}" . \
    && pnpm install --frozen-lockfile \
    && pnpm build

ENV NODE_ENV=production
ENV PORT=3000
EXPOSE 3000
CMD ["pnpm", "start"]
