# syntax=docker/dockerfile:1.7
ARG OPENCODE_VERSION=2.0.0
FROM ghcr.io/anomalyco/opencode:${OPENCODE_VERSION}

USER root

# Alpine packages for network operations and lightweight development.
RUN apk add --no-cache \
      bash bind-tools coreutils curl docker-cli docker-cli-compose ethtool fd file \
      findutils git github-cli iproute2 iputils lsof jq less make mtr nano net-tools \
      nmap nmap-ncat openssh-client openssl procps py3-pip py3-virtualenv python3 \
      ripgrep rsync socat tar tcpdump strace util-linux tmux traceroute unzip vim \
      wget yq zip build-base nodejs npm \
    && npm install --global pnpm \
    && python3 -m pip install --no-cache-dir --break-system-packages uv \
    && apk del build-base \
    && rm -rf /root/.cache /tmp/*

# Stable UID/GID for NAS bind mounts. OpenCode state remains under HOME.
RUN addgroup -g 1000 opencode \
    && adduser -D -u 1000 -G opencode -h /home/opencode opencode \
    && mkdir -p /workspace \
      /home/opencode/.config/opencode \
      /home/opencode/.local/share/opencode \
      /home/opencode/.local/state/opencode \
      /home/opencode/.cache \
    && chown -R opencode:opencode /workspace /home/opencode

ENV HOME=/home/opencode \
    USER=opencode \
    SHELL=/bin/bash \
    EDITOR=vim \
    VISUAL=vim \
    PNPM_HOME=/home/opencode/.local/share/pnpm \
    PATH=/home/opencode/.local/share/pnpm:/home/opencode/.local/bin:$PATH

COPY scripts/healthcheck.sh /usr/local/bin/opencode-healthcheck
COPY scripts/check-tools.sh /usr/local/bin/opencode-check-tools
COPY scripts/start-service.sh /usr/local/bin/opencode-start-service
RUN chmod 755 /usr/local/bin/opencode-healthcheck /usr/local/bin/opencode-check-tools /usr/local/bin/opencode-start-service

WORKDIR /workspace
USER opencode

HEALTHCHECK --interval=30s --timeout=5s --start-period=30s --retries=3 \
  CMD ["/usr/local/bin/opencode-healthcheck"]

ENTRYPOINT ["opencode"]
CMD ["serve", "--hostname", "127.0.0.1", "--port", "4096"]
