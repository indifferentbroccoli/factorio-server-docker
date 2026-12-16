FROM golang:1.23.1-alpine AS rcon-cli_builder

ARG RCON_VERSION="0.10.3"
ARG RCON_TGZ_SHA1SUM=33ee8077e66bea6ee097db4d9c923b5ed390d583

WORKDIR /build

# install rcon
SHELL ["/bin/ash", "-o", "pipefail", "-c"]

ENV CGO_ENABLED=0
RUN wget -q https://github.com/gorcon/rcon-cli/archive/refs/tags/v${RCON_VERSION}.tar.gz -O rcon.tar.gz \
    && echo "${RCON_TGZ_SHA1SUM}" rcon.tar.gz | sha1sum -c - \
    && tar -xzvf rcon.tar.gz \
    && rm rcon.tar.gz \
    && mv rcon-cli-${RCON_VERSION}/* ./ \
    && rm -rf rcon-cli-${RCON_VERSION} \
    && go build -v ./cmd/gorcon

FROM --platform=linux/amd64 debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    ca-certificates \
    unzip \
    gettext-base \
    procps \
    jq \
    xz-utils \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

RUN useradd -m -s /bin/bash factorio
COPY --from=rcon-cli_builder /build/gorcon /usr/bin/rcon-cli

LABEL maintainer="support@indifferentbroccoli.com" \
    name="indifferentbroccoli/factorio-server-docker" \
    github="https://github.com/indifferentbroccoli/factorio-server-docker" \
    dockerhub="https://hub.docker.com/r/indifferentbroccoli/factorio-server-docker"

ENV HOME=/home/factorio \
    SERVER_DIR=/factorio

COPY --chown=factorio:factorio ./scripts /home/factorio/server/

COPY branding /branding

RUN mkdir -p /factorio && \
    chown -R factorio:factorio /factorio && \
    chmod -R 777 /factorio && \
    chmod +x /home/factorio/server/*.sh

USER factorio

WORKDIR /home/factorio/server

HEALTHCHECK --start-period=5m \
            CMD pgrep "factorio" > /dev/null || exit 1

ENTRYPOINT ["/home/factorio/server/init.sh"]