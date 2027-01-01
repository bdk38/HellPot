# Changelog

All notable changes to **HellPot Community** (`bdk38/HellPot`) are documented here.

Format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Docs
- README badges refreshed: removed the retired Go Report Card and shut-down godoc.org badges, and added CI status, latest release, Docker Hub, GHCR, pkg.go.dev, and OpenSSF Scorecard badges. Added a weekly OpenSSF Scorecard workflow that publishes results and uploads them to code scanning.

### Security
- Replaced CodeQL default setup with the `.github/workflows/codeql.yml` workflow, so that pull requests from Dependabot also get Go and GitHub Actions analysis.
- Pinned all GitHub Actions in `go.yml` and `release.yml` to full commit SHAs, and pinned `govulncheck` in CI to `v1.11.0`.
- Added Sigstore keyless signing (Cosign) for release `checksums.txt` (`checksums.txt.sigstore.json`) and multi-arch Docker images on Docker Hub and GHCR, SLSA build provenance attestations (`actions/attest-build-provenance` + `hellpot_<VERSION>.intoto.jsonl` release asset), and Buildx provenance/SBOM attestations on container images.
- Default `http.unix_socket_permissions` changed from `0666` to `0660`, so only HellPot's user and group can connect to the Unix socket. Setups whose reverse proxy runs as a different user may need to add that user to HellPot's group or set the permission back to `0666`.

## [0.7.4] - 2026-12-25

### Added
- Release `tar.gz` archives for Linux (`amd64`, `arm64`, `armv7`, `386`) and macOS (`amd64`, `arm64`), each bundling `hellpot`, `LICENSE`, `README.md`, and a sample `config.toml` (#92)
- Linux packages (`.deb`, `.rpm`, `.apk`) for `amd64`, `arm64`, `armv7`, and `386`, installing `/usr/bin/hellpot`, `/etc/hellpot/config.toml`, and a hardened systemd unit that is disabled by default (#92)
- `checksums.txt` (SHA-256) covering all release archives and packages (#92)
- Multi-arch Docker images (`linux/amd64`, `linux/arm64`, `linux/arm/v7`) on the non-root distroless `static-debian13` base, published to Docker Hub and to GitHub Container Registry at `ghcr.io/bdk38/hellpot-community` (#92, #93)

### Changed
- Bump Go toolchain to 1.26.12 (security patch catch-up from 1.26.5) (#91)
- Oversized request bodies now receive `413 Content Too Large` instead of `400`, and a request declaring an oversized body with `Expect: 100-continue` is rejected with 413 immediately, before `100 Continue` is sent (via fasthttp 1.83.0)

### Fixed
- Request targets containing a literal `#` (raw fragment marker) are now rejected with `400 Bad Request` (via fasthttp 1.82.0)
- Request trailers are no longer visible through header lookups, so a client can no longer spoof the logged client IP by sending the configured `http.real_ip_header` as a trailer (via fasthttp 1.83.0)

### Dependencies
- Bump `github.com/valyala/fasthttp` 1.78.0 → 1.84.0 (#86, #87, #88, #89, #90)
- Bump indirect deps: `golang.org/x/sys` 0.50.0 → 0.51.0, `github.com/klauspost/compress` 1.20.4 → 1.21.0, `golang.org/x/net` 0.62.0 → 0.65.0, `golang.org/x/text` 0.43.0 → 0.45.0, `github.com/molecule-man/go-brrr` 1.3.1 → 1.3.2-0.20261101111244-7f3bd1ff320b

## [0.7.3] - 2026-11-10

### Dependencies
- Bump `github.com/valyala/fasthttp` 1.73.0 → 1.78.0 (bug fixes and performance; no API changes affecting HellPot)
- Bump `github.com/knadh/koanf/v2` 2.3.6 → 2.4.1 and `koanf/providers/env/v2` 2.0.1 → 2.0.2
- Bump indirect deps: `fsnotify` 1.10.1, `go-viper/mapstructure/v2` 2.5.0, `klauspost/compress` 1.20.4, `golang.org/x/sys` 0.50.0

## [0.7.2] - 2026-08-30

### Changed
- Bump Go toolchain to 1.26.5 (security patch catch-up from 1.25.8)
- Resync `docker_config.toml` with full `config.toml` (performance/logging keys were missing)
- Docker Compose defaults to named volumes (no host `sudo install` setup); simplify README Docker flow

## [0.7.1] - 2026-08-08

### Changed
- Repository housecleaning: single canonical release workflow, docs hygiene
- Config surface refactored from many package-level globals into typed structs
  (`HTTPConfig`, `PerformanceConfig`, `LoggerConfig`, `DeceptionConfig`)
- Default `config.toml` documents logging and performance knobs more completely
- Docker build now accepts a `VERSION` build-arg (no reliance on git tags inside the image build)
- Release workflow optionally publishes multi-arch Docker images when Docker Hub secrets are present

### Dependencies
- Bump `github.com/knadh/koanf/*` and `github.com/valyala/fasthttp` (and transitive deps)
- Bump GitHub Actions `actions/checkout` and `actions/setup-go` to v7

### Fixed
- Removed overlapping release workflows / slash-command dispatch that caused branch and asset confusion

## [0.7.0] - 2026-05-29

### Added
- Dual logging: system log + access log
- Pre-generated Markov chunk pool for lower per-connection CPU cost
- Per-connection and global bandwidth rate limiting
- Performance config validation with safe fallbacks

### Fixed
- Write granularity under rate limiting (smooth 4KB slices, faster disconnect detection)
- Chunk pool / rate limiter init-order bug (config was always zero during package `init`)
- Infinite loop in chunk pool generation when remaining buffer was too small for a token
- Logger pre-init guards

### Changed
- Release assets limited to Linux + macOS (Windows dropped from release matrix)

## [0.6.4] - 2026-04-12

### Changed
- Dependency maintenance
- Maintained forks for archived `mitchellh/reflectwalk` and `mitchellh/copystructure`

## [0.6.3] - 2026-03-11

### Changed
- Go toolchain updated to 1.25.8
- Docker base image / config refresh

## [0.6.2] - 2026-03-08

### Changed
- Release workflow cleanup (drop 386 builds / GHCR push path from legacy workflow)

## [0.6.1] - 2026-03-08

### Fixed
- `logger.debug` and `logger.trace` in config.toml now actually work
- CLI flag parsing rewritten with Go's standard `flag` package (more reliable)
- Debug/trace override logic now correctly defaults to INFO level

### Changed
- Configuration engine migrated toward koanf/TOML embed defaults

## [0.6.0] - 2026-03-07

### Added
- Community fork baseline under `bdk38/HellPot`
- Docker/distroless packaging improvements
- Community branding / banner updates
