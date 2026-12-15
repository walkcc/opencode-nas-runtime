# OpenCode NAS Runtime

An AMD64-focused custom runtime based on the official OpenCode v2 container. It adds network diagnostics, SSH/Git, and lightweight Node.js/Python tooling for a NAS-hosted agent.

## Included tools

- System: Bash, Git, OpenSSH client, coreutils, findutils, procps, file, less, vim, nano, zip/unzip, tar.
- Network: iproute2, ping, dig, traceroute, mtr, tcpdump, nmap/nc, curl, wget, OpenSSL, ethtool, socat.
- Development: Node.js, npm, pnpm, Python 3, pip, virtualenv, uv, make.
- Productivity: jq, yq, ripgrep, fd, rsync, tmux, GitHub CLI, Docker CLI and Compose plugin.

The image does not include a Docker daemon. Docker administration is an optional high-risk socket mount described below.

## Architecture

- OpenCode runs in server mode on port `4096`.
- A Tailscale sidecar shares its network namespace.
- No host port is published. Access it from an authenticated tailnet device at `http://opencode-nas:4096` or the Tailscale IP.
- OpenCode HTTP Basic Auth username is `opencode`; set the password with `OPENCODE_PASSWORD`.
- Named volumes persist OpenCode config, sessions, state, and cache.
- Workspace, Git config, and SSH config are bind-mounted.

## Deploy on NAS

```sh
mkdir -p workspace ssh git-config
cp .env.example .env
cp git-config.example git-config/config
chmod 600 .env
chmod 700 ssh
```

Edit `.env` and set:
- `TS_AUTHKEY`: a Tailscale auth key.
- `OPENCODE_PASSWORD`: a long random password.
- `TS_HOSTNAME`: the device name shown in your tailnet.

Place SSH private keys in `./ssh/` and apply restrictive permissions. Keep `known_hosts` in the same directory. Never commit this directory.

Start:

```sh
docker compose pull
docker compose up -d
docker compose logs -f opencode
```

Open `http://opencode-nas:4096` from a device connected to the same tailnet. If MagicDNS is unavailable, use the Tailscale IP.

Health check:

```sh
docker compose exec opencode /usr/local/bin/opencode-healthcheck
```

Tool verification:

```sh
docker compose exec opencode /usr/local/bin/opencode-check-tools
```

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
- Do not expose port 4096 to the public Internet.
- Tailscale access remains governed by your tailnet ACL/grants.
- `tcpdump`, raw ICMP, and some network operations require capabilities. The Tailscale sidecar receives `NET_RAW`; the OpenCode container is not privileged.
- Access to remote routers and NAS hosts should use dedicated SSH accounts with narrowly scoped sudo rules where possible.
- Review OpenCode's permission policy before allowing unattended shell execution.

## License

MIT
