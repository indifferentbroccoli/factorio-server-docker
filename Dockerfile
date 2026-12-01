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

LABEL maintainer="support@indifferentbroccoli.com" 
#       name="indifferentbroccoli/projectzomboid-server-docker" \
#       github="https://github.com/indifferentbroccoli/projectzomboid-server-docker" \
#       dockerhub="https://hub.docker.com/r/indifferentbroccoli/projectzomboid-server-docker"

ENV HOME=/home/factorio

COPY ./scripts /home/factorio/server/

COPY branding /branding

RUN mkdir -p /factorio && \
    chmod -R 777 /factorio && \
    chmod +x /home/factorio/server/*.sh

USER factorio

WORKDIR /home/factorio/server

HEALTHCHECK --start-period=5m \
            CMD pgrep "factorio" > /dev/null || exit 1

ENTRYPOINT ["/home/factorio/server/init.sh"]