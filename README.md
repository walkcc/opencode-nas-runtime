# OpenCode NAS Runtime

An AMD64-focused custom runtime based on the official OpenCode v2 container. It adds network diagnostics, SSH/Git, and lightweight Node.js/Python tooling for a NAS-hosted agent.

## Included tools

- System: Bash, Git, OpenSSH client, coreutils, findutils, procps, file, less, vim, nano, zip/unzip, tar.
- Network: iproute2, ping, dig, traceroute, mtr, tcpdump, nmap/nc, curl, wget, OpenSSL, ethtool, socat.
- Development: Node.js, npm, pnpm, Python 3, pip, virtualenv, uv, make.
- Productivity: jq, yq, ripgrep, fd, rsync, tmux, GitHub CLI, Docker CLI and Compose plugin.

The image does not include a Docker daemon. Docker administration is an optional high-risk socket mount described below.

## Remote access architecture

- OpenCode runs its background service inside the container, bound to loopback on port `4096`.
- Remote access uses OpenCode's native OpenTunnel feature (`opencode pair --remote`).
- No Tailscale/WireGuard sidecar is installed.
- No host ports are published; the service is not directly exposed to the LAN or public Internet.
- Keep the OpenCode service password enabled. The username is `opencode`.
- Native remote pairing requires an OpenCode 2.x build that supports OpenTunnel. The workflow resolves the latest stable 2.x release by default.

## Deploy on NAS

```sh
mkdir -p workspace ssh git-config
cp .env.example .env
cp git-config.example git-config/config
chmod 600 .env
chmod 700 ssh
```

Edit `.env` and set a long random `OPENCODE_PASSWORD`.

Place SSH private keys in `./ssh/` and apply restrictive permissions. Keep `known_hosts` in the same directory. Never commit this directory.

Start:

```sh
docker compose pull
docker compose up -d
docker compose logs -f opencode
```

Enable OpenCode's native remote tunnel once:

```sh
docker compose exec opencode opencode pair --remote --yes
```

OpenCode will print a pairing link/QR code. Pair your mobile client using that link. The tunnel is managed by OpenCode; do not configure Tailscale or publish port 4096 for remote access.

To inspect the service:

```sh
docker compose exec opencode opencode service status
docker compose exec opencode /usr/local/bin/opencode-healthcheck
```

Tool verification:

```sh
docker compose exec opencode /usr/local/bin/opencode-check-tools
```

If the container is recreated, the OpenCode config and state volumes are retained. If the remote tunnel is no longer active, run the pairing command again and follow the CLI prompts.

## Optional Docker administration

**Warning:** mounting `/var/run/docker.sock` gives OpenCode effectively root-equivalent control over the NAS Docker daemon. It can create privileged containers, mount host paths, and modify or destroy host data. Do not enable this for routine network troubleshooting.

If you explicitly accept that risk:

```sh
stat -c '%g' /var/run/docker.sock
```

Set `DOCKER_GID` in `.env`, then:

```sh
docker compose -f docker-compose.yml -f docker-compose.docker-admin.yml up -d
```

The Docker CLI is included in the image; the Docker daemon remains on the NAS host.

## Image updates

GitHub Actions:
- Builds on relevant pushes to `main`.
- Runs daily at 03:17 UTC and resolves the newest stable OpenCode `2.x` release.
- Publishes `latest` and a version tag to GHCR.
- Supports manual builds with a specific version or `latest`.

The first GHCR package may be private by default. After the first publish, open the package settings on GitHub and set package visibility to Public if public pulls are desired.

## Security notes

- Never commit `.env`, SSH keys, Git credentials, provider API keys, or personal network details.
- OpenTunnel creates an Internet-reachable endpoint. Keep authentication enabled and never share pairing links.
- Do not publish port 4096 on the router or NAS firewall.
- Access to remote routers and NAS hosts should use dedicated SSH accounts with narrowly scoped sudo rules where possible.
- Review OpenCode's permission policy before allowing unattended shell execution.

## License

MIT
