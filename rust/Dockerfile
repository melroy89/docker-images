ARG rust_version=1.100.1

FROM rust:${rust_version}-trixie

ARG pnpm_version=12.29.0
ARG node_version=26.15.0
ARG build_date=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

LABEL org.opencontainers.image.title="Rust image with Node.js" \
      org.opencontainers.image.description="Rust image with Node.js, pnpm, native Linux build tools and headless UI test support" \
      org.opencontainers.image.created="${build_date}" \
      org.opencontainers.image.authors="melroy@melroy.org" \
      org.opencontainers.image.url="https://gitlab.melroy.org/melroy/docker-images" \
      org.opencontainers.image.source="https://gitlab.melroy.org/melroy/docker-images"

# Install Node.js
RUN apt update && \
      apt install -y curl ca-certificates && \
      curl -fsSL "https://deb.nodesource.com/setup_${node_version%%.*}.x" | bash - && \
      apt install -y nodejs=${node_version}-1nodesource1 \
        build-essential cmake pkg-config rsync \
        libx11-dev libxcursor-dev libxi-dev libxkbcommon-dev libxkbcommon-x11-0 libxrandr-dev libwayland-dev \
        libgl1-mesa-dev libgl1-mesa-dri \
        procps python3 time xvfb && \
      apt install -y --no-install-recommends skopeo umoci && \
      apt clean && \
      rm -rf /var/lib/apt/lists/*

# Update npm to latest version
RUN npm install -g npm@latest

RUN npm install --global --force corepack@latest

# Enable pnpm for root user
RUN corepack enable pnpm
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

# Common Rust CI components
RUN rustup component add rustfmt clippy

# Create a non-root user with UID and GID 1000
# and use /build as home directory
RUN groupadd -g 1000 user && \
      useradd -u 1000 -g 1000 -m -d /build -s /bin/bash user

USER user
# Enable corepack and prepare pnpm for user 'user'
RUN corepack enable
# Pin pnpm version
RUN corepack prepare "pnpm@${pnpm_version}" --activate
# Configure pnpm store
RUN pnpm config set store-dir .pnpm-store

# Match the upstream Rust image and GitLab Runner's checkout/helper user.
# Consumers can explicitly select the prepared non-root account with USER user.
USER root
WORKDIR /build
