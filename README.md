
> **Note**: This is a community-maintained fork of HellPot to preserve the project and ensure its continued availability, maintenance and support. All credit for the original creation and design goes to [yunginnanet](https://github.com/yunginnanet). Original repository: [yunginnanet/HellPot](https://github.com/yunginnanet/HellPot)

<div align="center">
  <img src="https://tcp.ac/i/00ctL.gif" alt="HellPot"/>

[![Go Version](https://img.shields.io/github/go-mod/go-version/bdk38/HellPot)](https://github.com/bdk38/HellPot)
[![CI](https://github.com/bdk38/HellPot/actions/workflows/go.yml/badge.svg?branch=main)](https://github.com/bdk38/HellPot/actions/workflows/go.yml)
[![Latest release](https://img.shields.io/github/v/release/bdk38/HellPot)](https://github.com/bdk38/HellPot/releases)
[![Docker](https://img.shields.io/docker/v/bdk38/hellpot-community?label=docker)](https://hub.docker.com/r/bdk38/hellpot-community)
[![GHCR](https://img.shields.io/badge/GHCR-hellpot--community-blue)](https://github.com/bdk38/HellPot/pkgs/container/hellpot-community)
[![Go Reference](https://pkg.go.dev/badge/github.com/bdk38/HellPot.svg)](https://pkg.go.dev/github.com/bdk38/HellPot)
[![OpenSSF Scorecard](https://api.scorecard.dev/projects/github.com/bdk38/HellPot/badge)](https://scorecard.dev/viewer/?uri=github.com/bdk38/HellPot)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://github.com/bdk38/HellPot/blob/main/LICENSE)

</div>

# Summary

### Grave Consequences

HellPot is an endless HTTP honeypot that sends unruly bots straight to hell.
It uses a Markov engine to endlessly feed clients that ignore `robots.txt` an
infinite stream of classic-literature nonsense while looking *just* real enough
to keep them hooked.

---

**Latest release:** **[HellPot 0.7.4-Community](https://github.com/bdk38/HellPot/releases/tag/v0.7.4)**  
*Linux & macOS archives, `.deb` / `.rpm` / `.apk` packages, and multi-arch Docker images*

See [CHANGELOG.md](CHANGELOG.md) and [docs/RELEASING.md](docs/RELEASING.md).

---

## Installation

All release artifacts are published on the [GitHub Releases](https://github.com/bdk38/HellPot/releases) page alongside `checksums.txt` (SHA-256).

### Linux packages (`.deb`, `.rpm`, `.apk`)

Packages install `/usr/bin/hellpot`, a default config at `/etc/hellpot/config.toml` (bound to `127.0.0.1:8080`), and a hardened systemd unit at `/usr/lib/systemd/system/hellpot.service`. The service is **disabled by default** and is not started automatically on install.

**Debian / Ubuntu (`.deb`):**

```bash
# Replace VERSION and ARCH (amd64, arm64, armhf, i386)
curl -LO https://github.com/bdk38/HellPot/releases/download/vVERSION/hellpot_VERSION_ARCH.deb
sudo apt install ./hellpot_VERSION_ARCH.deb
```

**RHEL / Fedora / Rocky / AlmaLinux (`.rpm`):**

```bash
# Replace VERSION and ARCH (x86_64, aarch64, armv7hl, i386)
curl -LO https://github.com/bdk38/HellPot/releases/download/vVERSION/hellpot-VERSION-1.ARCH.rpm
sudo dnf install ./hellpot-VERSION-1.ARCH.rpm
```

**Alpine Linux (`.apk`):**

```bash
# Replace VERSION and ARCH (x86_64, aarch64, armv7, x86)
curl -LO https://github.com/bdk38/HellPot/releases/download/vVERSION/hellpot_VERSION_ARCH.apk
sudo apk add --allow-untrusted ./hellpot_VERSION_ARCH.apk
```

**Enable and start with systemd** (after reviewing `/etc/hellpot/config.toml`):

```bash
sudo $EDITOR /etc/hellpot/config.toml
sudo systemctl daemon-reload
sudo systemctl enable --now hellpot
sudo journalctl -u hellpot -f
```

### Pre-built archives (Linux & macOS)

Static `tar.gz` archives include the `hellpot` binary, `LICENSE`, `README.md`, and sample `config.toml`:

| Platform | Architectures | Archive pattern |
|----------|---------------|-----------------|
| Linux | `amd64`, `arm64`, `armv7`, `386` | `hellpot_<VERSION>_linux_<ARCH>.tar.gz` |
| macOS | `amd64` (Intel), `arm64` (Apple Silicon) | `hellpot_<VERSION>_darwin_<ARCH>.tar.gz` |

```bash
# Example: Linux amd64 (swap OS/ARCH as needed)
tar -xzf hellpot_VERSION_linux_amd64.tar.gz
./hellpot --config config.toml
```

You can also generate a fresh default config in the current directory with `./hellpot --genconfig`.

### Verify a release

Releases include SHA-256 checksums (`checksums.txt`), a Sigstore keyless signature bundle (`checksums.txt.sigstore.json`), and SLSA build provenance attestations. Container images are also signed by digest with Cosign and carry Buildx provenance and SBOM attestations.

**Verify checksums and Sigstore signature:**

```bash
cosign verify-blob \
  --bundle checksums.txt.sigstore.json \
  --certificate-identity-regexp='https://github.com/bdk38/HellPot/.github/workflows/release.yml@refs/tags/v.*' \
  --certificate-oidc-issuer='https://token.actions.githubusercontent.com' \
  checksums.txt

# Linux
sha256sum --ignore-missing -c checksums.txt

# macOS
shasum -a 256 --ignore-missing -c checksums.txt
```

**Verify SLSA build provenance (GitHub CLI):**

```bash
gh attestation verify hellpot_VERSION_linux_amd64.tar.gz --repo bdk38/HellPot
```

**Verify a Docker image:**

```bash
cosign verify \
  --certificate-identity-regexp='https://github.com/bdk38/HellPot/.github/workflows/release.yml@refs/tags/v.*' \
  --certificate-oidc-issuer='https://token.actions.githubusercontent.com' \
  ghcr.io/bdk38/hellpot-community:VERSION
```

---

## Docker

Multi-arch images (`linux/amd64`, `linux/arm64`, `linux/arm/v7`) are published to Docker Hub at [`bdk38/hellpot-community`](https://hub.docker.com/r/bdk38/hellpot-community) and to GitHub Container Registry at [`ghcr.io/bdk38/hellpot-community`](https://github.com/bdk38/HellPot/pkgs/container/hellpot-community), using a non-root distroless runtime (`gcr.io/distroless/static-debian13:nonroot`, UID `65532`, no shell).

Tags do **not** use a leading `v` (e.g. `0.7.4`, `0.7`, `latest`).

### Pull and run

```bash
docker pull bdk38/hellpot-community:latest
# or, from GitHub Container Registry:
docker pull ghcr.io/bdk38/hellpot-community:latest
docker run -d --name hellpot -p 8080:8080 \
  -v hellpot-config:/config \
  -v hellpot-logs:/logs \
  bdk38/hellpot-community:latest
```

### Docker Compose

No host config/log directories to create. Compose uses named volumes that are
seeded from the image on first start.

```bash
git clone https://github.com/bdk38/HellPot.git
cd HellPot
docker compose up -d --build
docker compose logs -f
```

HellPot listens on host port **8080**.

### Edit the running config

```bash
docker compose cp hellpot:/config/config.toml ./config.toml
$EDITOR ./config.toml
docker compose cp ./config.toml hellpot:/config/config.toml
docker compose restart
```

### Config files in this repo

| File | Purpose |
|------|---------|
| `config.toml` | Host/binary default (same content as the embedded `--genconfig` template) |
| `internal/config/default_config.toml` | Embedded template used by `--genconfig` |
| `docker_config.toml` | Image/compose default — full config with Docker-only overrides (`bind_addr = 0.0.0.0`, logs under `/logs`, `docker_logging = true`) |

### Bind-mount config/logs on the host (optional)

If you prefer editing files directly under `./config` and `./logs`:

```bash
mkdir -p config logs
cp docker_config.toml config/config.toml
```

Then in `docker-compose.yml` switch the volume lines to:

```yaml
- ./config:/config
- ./logs:/logs
```

Only if the container cannot write logs (permission denied), fix ownership once:

```bash
sudo chown -R 65532:65532 config logs
```

---

## Building from Source

Requires the Go version in [`go.mod`](go.mod) (currently **Go 1.26.12**).

```bash
git clone https://github.com/bdk38/HellPot.git
cd HellPot
make
```

---

## Maintained dependency forks

Upstream `github.com/mitchellh/reflectwalk` and
`github.com/mitchellh/copystructure` are archived. This fork pins maintained
replacements via `replace` in `go.mod`:

- https://github.com/bdk38/reflectwalk
- https://github.com/bdk38/copystructure

---

## Releasing / contributing

- Release process: [docs/RELEASING.md](docs/RELEASING.md)
- Security policy: [SECURITY.md](SECURITY.md)
- Changelog: [CHANGELOG.md](CHANGELOG.md)

While these upgrades represent meaningful progress, the fork remains a work in
progress and further enhancements are planned. Issues, feature requests, and
pull requests are warmly welcomed.

## Development Transparency

Some features and fixes in HellPot were developed with the assistance of AI
tools. See
[AI assistance in Development discussion](https://github.com/bdk38/HellPot/discussions/67)
for full details on process, background, and philosophy around transparency.
