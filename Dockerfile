# ==============================================================================
# Build Stage: Cross-compile natively on $BUILDPLATFORM (no QEMU emulation)
# ==============================================================================
FROM --platform=$BUILDPLATFORM golang:1.26.12@sha256:32e4116251cf38ec753a68834050bf4c973d3fd6678ffc02a0d932d1bcd4b0f3 AS build

WORKDIR /go/src/app

ARG TARGETOS
ARG TARGETARCH
ARG TARGETVARIANT
# Optional version injected by CI with leading "v" (e.g. v0.7.4).
# Left empty by default so local builds use internal/config/globals.go Version.
ARG VERSION=

# Cache dependencies
COPY go.mod go.sum ./
RUN go mod download

# Copy source
COPY . .

# Quality control (runs natively on $BUILDPLATFORM)
RUN go vet -v ./...
RUN go test -v ./...

# Build static binary for target platform
RUN set -eu; \
    GOARM_VAL=""; \
    if [ "$TARGETARCH" = "arm" ] && [ -n "$TARGETVARIANT" ]; then \
      GOARM_VAL="${TARGETVARIANT#v}"; \
    fi; \
    LDFLAGS="-s -w"; \
    if [ -n "$VERSION" ]; then \
      LDFLAGS="$LDFLAGS -X main.version=$VERSION"; \
    fi; \
    CGO_ENABLED=0 GOOS="$TARGETOS" GOARCH="$TARGETARCH" GOARM="$GOARM_VAL" \
      go build -trimpath -ldflags "$LDFLAGS" -o /app ./cmd/HellPot

# Prepare runtime directories and Docker default config.
# docker_config.toml is the full config template with container-specific values
# (0.0.0.0 bind, /logs paths, docker_logging). Keep it synced with config.toml.
RUN mkdir -p /config /logs && \
    cp docker_config.toml /config/config.toml

# ==============================================================================
# Final Stage: Minimal non-root distroless runtime (Debian 13.8, 0 CVEs, no shell)
# ==============================================================================
FROM gcr.io/distroless/static-debian13:nonroot@sha256:8ce6dd87e9823c5b48dcfb2c8604714ccb351ce59607327bcc4957448da279b5

LABEL org.opencontainers.image.title="HellPot" \
      org.opencontainers.image.description="Endless HTTP honeypot that traps unruly bots in a Markov stream" \
      org.opencontainers.image.source="https://github.com/bdk38/HellPot" \
      org.opencontainers.image.licenses="MIT"

COPY --from=build --chown=65532:65532 /app /app
COPY --from=build --chown=65532:65532 /config /config
COPY --from=build --chown=65532:65532 /logs /logs

VOLUME ["/config", "/logs"]
EXPOSE 8080
USER 65532:65532

ENTRYPOINT ["/app", "-c", "/config/config.toml"]
