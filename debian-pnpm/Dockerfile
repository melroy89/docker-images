ARG node_version=current
ARG debian_version=trixie

FROM node:${node_version}-${debian_version}-slim

ARG pnpm_version=12.29.0
ARG build_date=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

LABEL org.opencontainers.image.title="Node.js image Debian with pnpm" \
      org.opencontainers.image.description="Node.js image using Debian with pnpm" \
      org.opencontainers.image.created="${build_date}" \
      org.opencontainers.image.authors="melroy@melroy.org" \
      org.opencontainers.image.url="https://gitlab.melroy.org/melroy/docker-images" \
      org.opencontainers.image.source="https://gitlab.melroy.org/melroy/docker-images"

# Update npm to latest version
RUN npm install -g npm@latest

RUN npm install --global --force corepack@latest

# Enable corepack and prepare pnpm for root user
RUN corepack enable
# Pin pnpm version
RUN corepack prepare "pnpm@${pnpm_version}" --activate
# Configure pnpm store
RUN pnpm config set store-dir .pnpm-store

# Disable turbo telemetry
ENV TURBO_TELEMETRY_DISABLED=1
# Set pnpm global bin directory and add it to PATH
ENV PNPM_HOME="/root/.local/share/pnpm"
ENV PATH="${PATH}:${PNPM_HOME}"

# Create the directory and tell pnpm explicitly to use it
# This bypasses the need for 'pnpm setup'
RUN mkdir -p "$PNPM_HOME" && \
    pnpm config set global-bin-dir "$PNPM_HOME"

# Add turbo globally
RUN pnpm add turbo --global

# Enable corepack and prepare pnpm for node user
USER node
RUN corepack enable
# Pin pnpm version
RUN corepack prepare "pnpm@${pnpm_version}" --activate
# Configure pnpm store
RUN pnpm config set store-dir .pnpm-store

# Switch back to root for the CMD
USER root

CMD ["node"]
