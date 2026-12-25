# Releasing HellPot Community

This repository uses **one** release path to avoid the branch/tag confusion
that previously came from overlapping workflows and slash-commands.

## Canonical process

1. Land all intended changes on `main` via PR.
2. Update version metadata on `main` before tagging:
   - `internal/config/globals.go` → `Version`
   - `CHANGELOG.md` → new `## [X.Y.Z] - YYYY-MM-DD` section (used directly as the GitHub Release body)
   - `README.md` latest-release links (if needed)
   - `SECURITY.md` supported versions (if needed)
3. Ensure CI is green on `main`.
4. Tag **from `main` only**:

   ```bash
   git checkout main
   git pull origin main
   git tag -a vX.Y.Z -m "HellPot Community vX.Y.Z"
   git push origin main --tags
   ```

5. GitHub Actions workflow **Release** (`.github/workflows/release.yml`) will:
   - run GoReleaser v2 (`.goreleaser.yaml`) to build:
     - static `tar.gz` archives for Linux (`amd64`, `arm64`, `armv7`, `386`) and macOS (`amd64`, `arm64`) containing `hellpot`, `LICENSE`, `README.md`, and `config.toml`
     - Linux packages (`.deb`, `.rpm`, `.apk`) installing `/usr/bin/hellpot`, `/etc/hellpot/config.toml`, and a disabled-by-default systemd unit (`/usr/lib/systemd/system/hellpot.service`)
     - `checksums.txt` (SHA-256) and its Sigstore keyless signature bundle (`checksums.txt.sigstore.json`)
   - publish the GitHub Release using the matching section of `CHANGELOG.md`
   - generate SLSA build provenance via `actions/attest-build-provenance` and upload `hellpot_<VERSION>.intoto.jsonl` to the release
   - build, attest (provenance + SBOM), push, and Cosign-sign multi-arch Docker images (`linux/amd64`, `linux/arm64`, `linux/arm/v7`) tagged `X.Y.Z`, `X.Y`, and `latest` to:
     - Docker Hub `bdk38/hellpot-community`, when `DOCKERHUB_USERNAME` / `DOCKERHUB_TOKEN` secrets exist
     - GitHub Container Registry `ghcr.io/bdk38/hellpot-community`, using the workflow `GITHUB_TOKEN` (`packages: write`)

## Verify a release

Verify `checksums.txt` with Cosign, then check your downloaded archive or package against it:

```bash
cosign verify-blob \
  --bundle checksums.txt.sigstore.json \
  --certificate-identity-regexp='https://github.com/bdk38/HellPot/.github/workflows/release.yml@refs/tags/v.*' \
  --certificate-oidc-issuer='https://token.actions.githubusercontent.com' \
  checksums.txt

sha256sum --ignore-missing -c checksums.txt
```

Verify SLSA build provenance with the GitHub CLI:

```bash
gh attestation verify hellpot_<VERSION>_linux_amd64.tar.gz --repo bdk38/HellPot
```

Verify a container image (Docker Hub or GHCR):

```bash
cosign verify \
  --certificate-identity-regexp='https://github.com/bdk38/HellPot/.github/workflows/release.yml@refs/tags/v.*' \
  --certificate-oidc-issuer='https://token.actions.githubusercontent.com' \
  ghcr.io/bdk38/hellpot-community:<VERSION>
```

## Dry-run testing

You can test the full GoReleaser and multi-arch Docker build without publishing
by running **Actions → Release → Run workflow** with `dry_run: true`.

## Rules of the road

- **Do not** create releases from feature branches.
- **Do not** use issue comment slash-commands for releases (removed).
- **Do not** manually draft a GitHub Release and expect a second workflow to
  rebuild everything — tagging `main` is enough.
- Prefer annotated tags: `git tag -a`.
- Tag names must match `v*` (example: `v0.7.4`).

## After a release

1. Confirm the Actions run succeeded.
2. Spot-check one Linux archive/package and one macOS archive download + `checksums.txt`.
3. If Docker secrets are configured, confirm the `X.Y.Z`, `X.Y`, and `latest` tags and multi-arch manifests on Docker Hub.
4. Confirm the same tags on GHCR:

   ```bash
   docker pull ghcr.io/bdk38/hellpot-community:<ver>
   ```

   After the **first** push, the GHCR package defaults to **private**. Set its visibility to **public** once under the package settings (HellPot → Packages → `hellpot-community` → Package settings → Change visibility). Later releases keep that visibility.
5. Close any milestone / note unreleased items still on `main`.

## Why this is strict

Earlier maintenance used multiple release workflows (`release.yml`,
`release-command.yml`) plus a `/release` slash-command dispatcher. That made
it easy for Copilot/automation to cut tags from the wrong branch or publish
duplicate/conflicting assets. The extra paths were removed on purpose.
