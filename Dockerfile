# syntax=docker/dockerfile:1.7

ARG NODE_VERSION=24.22.1
ARG GO_VERSION=1.26.12
ARG DEBIAN_RELEASE=bookworm

FROM node:${NODE_VERSION}-${DEBIAN_RELEASE}-slim@sha256:55fb5f5a527ea2c5c4a95f963e48ef90aa38c7b346054fdc8ee9957a2b55d205 AS frontend-build
WORKDIR /src/web

COPY web/package.json web/package-lock.json ./
RUN --mount=type=cache,target=/root/.npm \
    npm ci --no-audit --no-fund

COPY web/ ./
COPY scripts/generate-frontend-license-bundle.mjs /tools/generate-frontend-license-bundle.mjs
COPY third_party/license-overrides/npm/ /license-overrides/npm/
RUN npm run build && \
    node /tools/generate-frontend-license-bundle.mjs \
      package-lock.json \
      node_modules \
      /out/dependency-licenses \
      /license-overrides/npm

FROM golang:${GO_VERSION}-${DEBIAN_RELEASE}@sha256:3b99e9aac875be108f84977411858dff8155b1ee26f154a4c025139f7b3353ff AS librespeed-build
ARG LIBRESPEED_VERSION=v1.0.13
ARG LIBRESPEED_PATCH_VERSION=multispeed.dns2.xnet064
ARG LIBRESPEED_X_NET_VERSION=v0.64.0
ARG BUILD_DATE=unknown
ENV CGO_ENABLED=0 \
    GOOS=linux \
    GOARCH=amd64
WORKDIR /build

# LibreSpeed is built from its immutable LGPL tag plus the documented
# MultiSpeed source-bound DNS overlay. The upstream archive, complete overlay,
# integration test, license, and module metadata ship in the runtime image.
COPY third_party/librespeed/ /overlay/
COPY scripts/generate-go-license-bundle.go /tools/generate-go-license-bundle.go
RUN --mount=type=cache,target=/go/pkg/mod \
    --mount=type=cache,target=/root/.cache/go-build \
    set -eux; \
    go mod download "github.com/librespeed/speedtest-cli@${LIBRESPEED_VERSION}"; \
    module_dir="/go/pkg/mod/github.com/librespeed/speedtest-cli@${LIBRESPEED_VERSION}"; \
    mkdir -p /build/librespeed; \
    cp -a "${module_dir}/." /build/librespeed/; \
    chmod -R u+w /build/librespeed; \
    cd /build/librespeed; \
    go get "golang.org/x/net@${LIBRESPEED_X_NET_VERSION}"; \
    test "$(go list -m -f '{{.Version}}' golang.org/x/net)" = "${LIBRESPEED_X_NET_VERSION}"; \
    test "$(grep -Fc 'defaultDialer.LocalAddr = localTCPAddr' speedtest/speedtest.go)" = 1; \
    sed -i '/defaultDialer.LocalAddr = localTCPAddr/a\	defaultDialer.Resolver = newSourceBoundResolver(addr.IP)\n\tif err := restrictDialerToAllowedServerEndpoints(defaultDialer); err != nil { return nil, err }' speedtest/speedtest.go; \
    install -m 0644 /overlay/source_bound_resolver.go speedtest/source_bound_resolver.go; \
    install -m 0644 /overlay/source_bound_resolver_test.go speedtest/source_bound_resolver_test.go; \
    install -m 0755 /overlay/build-corresponding-source.sh build-corresponding-source.sh; \
    install -m 0644 /usr/share/common-licenses/GPL-3 COPYING; \
    install -m 0644 LICENSE COPYING.LESSER; \
    go mod vendor; \
    go test -mod=vendor -count=1 -run '^(TestSourceBoundResolverUsesSelectedSourceForUDPAndTCPFallback|TestCustomServerDestinationGuard.*)$' ./speedtest; \
    go build -mod=vendor -trimpath -buildvcs=false \
      -ldflags "-s -w -X github.com/librespeed/speedtest-cli/defs.ProgName=librespeed-cli -X github.com/librespeed/speedtest-cli/defs.ProgVersion=${LIBRESPEED_VERSION}+${LIBRESPEED_PATCH_VERSION} -X github.com/librespeed/speedtest-cli/defs.BuildDate=${BUILD_DATE}" \
      -o /out/librespeed-cli \
      ./main.go; \
    test -x /out/librespeed-cli; \
    GOFLAGS=-mod=mod go run /tools/generate-go-license-bundle.go /out/dependency-licenses ./main.go; \
    install -D -m 0644 COPYING /out/notices/COPYING; \
    install -m 0644 COPYING.LESSER /out/notices/COPYING.LESSER; \
    install -D -m 0644 go.mod /out/notices/go.mod; \
    if [ -f go.sum ]; then install -m 0644 go.sum /out/notices/go.sum; fi; \
    install -D -m 0644 /overlay/README.md /out/notices/multispeed-source-bound-dns/README.md; \
    install -m 0644 /overlay/source_bound_resolver.go /out/notices/multispeed-source-bound-dns/source_bound_resolver.go; \
    install -m 0644 /overlay/source_bound_resolver_test.go /out/notices/multispeed-source-bound-dns/source_bound_resolver_test.go; \
    mkdir -p /out/source; \
    tar --sort=name --mtime='UTC 1970-01-01' --owner=0 --group=0 --numeric-owner \
      -C /build/librespeed \
      -cf "/out/source/librespeed-cli-${LIBRESPEED_VERSION}-multispeed-corresponding-source.tar" \
      .; \
    gzip -n "/out/source/librespeed-cli-${LIBRESPEED_VERSION}-multispeed-corresponding-source.tar"; \
    cd /out/source; \
    sha256sum "librespeed-cli-${LIBRESPEED_VERSION}-multispeed-corresponding-source.tar.gz" > "librespeed-cli-${LIBRESPEED_VERSION}-multispeed-corresponding-source.tar.gz.sha256"

FROM golang:${GO_VERSION}-${DEBIAN_RELEASE}@sha256:3b99e9aac875be108f84977411858dff8155b1ee26f154a4c025139f7b3353ff AS backend-build
ARG VERSION=dev
ARG VCS_REF=unknown
ARG BUILD_DATE=unknown
ARG TARGETOS=linux
ARG TARGETARCH=amd64
ENV CGO_ENABLED=0
WORKDIR /src

COPY go.mod go.sum ./
RUN --mount=type=cache,target=/go/pkg/mod \
    go mod download

COPY . .
RUN rm -rf internal/frontend/dist && mkdir -p internal/frontend/dist
COPY --from=frontend-build /src/web/dist/ ./internal/frontend/dist/

RUN --mount=type=cache,target=/go/pkg/mod \
    --mount=type=cache,target=/root/.cache/go-build \
    set -eux; \
    test "${TARGETOS}" = linux; \
    test "${TARGETARCH}" = amd64; \
    go run ./scripts/generate-go-license-bundle.go /out/dependency-licenses ./cmd/multispeed; \
    GOOS=linux GOARCH=amd64 go build \
      -trimpath \
      -buildvcs=false \
      -ldflags "-s -w -X main.version=${VERSION} -X main.gitCommit=${VCS_REF} -X main.buildTime=${BUILD_DATE}" \
      -o /out/multispeed \
      ./cmd/multispeed

FROM debian:${DEBIAN_RELEASE}-slim@sha256:e67eeead736ff7bbe258ef088bff683635c561b1fcfefad0806c1df4ab49ce0e AS runtime
ARG VERSION=dev
ARG VCS_REF=unknown
ARG BUILD_DATE=unknown
ARG LIBRESPEED_VERSION=v1.0.13
ARG LIBRESPEED_PATCH_VERSION=multispeed.dns2.xnet064
ARG LIBRESPEED_X_NET_VERSION=v0.64.0

LABEL org.opencontainers.image.title="MultiSpeed" \
      org.opencontainers.image.description="Production-ready multi-WAN speed-test monitor" \
      org.opencontainers.image.source="https://github.com/dude2k/MultiSpeed" \
      org.opencontainers.image.licenses="MIT AND LGPL-3.0-only AND LGPL-3.0-or-later" \
      org.opencontainers.image.version="${VERSION}" \
      org.opencontainers.image.revision="${VCS_REF}" \
      org.opencontainers.image.created="${BUILD_DATE}" \
      io.multispeed.librespeed.version="${LIBRESPEED_VERSION}" \
      io.multispeed.librespeed.patch="${LIBRESPEED_PATCH_VERSION}" \
      io.multispeed.librespeed.x-net.version="${LIBRESPEED_X_NET_VERSION}" \
      io.multispeed.ookla.included="false"

RUN set -eux; \
    apt-get update; \
    apt-get install --yes --no-install-recommends \
      apt bsdutils ca-certificates iproute2 libapt-pkg6.0 libblkid1 libc-bin libc6 \
      libmount1 libpam-modules libpam-modules-bin libpam-runtime libpam0g \
      libpcre2-8-0 libsmartcols1 libuuid1 libzstd1 login mount passwd perl-base tzdata \
      util-linux util-linux-extra zlib1g; \
    rm -rf /var/lib/apt/lists/*; \
    groupadd --system --gid 10001 multispeed; \
    useradd --system --uid 10001 --gid multispeed --home-dir /nonexistent --shell /usr/sbin/nologin multispeed; \
    install -d -o multispeed -g multispeed -m 0750 /data; \
    install -d -o root -g root -m 0755 /opt/multispeed/providers; \
    install -d -o root -g root -m 0755 /usr/share/doc/librespeed-cli; \
    install -d -o root -g root -m 0755 /usr/share/doc/multispeed/third-party; \
    install -d -o root -g root -m 0755 /opt/multispeed/release-artifacts

COPY --from=backend-build --chown=root:root /out/multispeed /usr/local/bin/multispeed
COPY --from=librespeed-build --chown=root:root /out/librespeed-cli /usr/local/bin/librespeed-cli
COPY --from=librespeed-build --chown=root:root /out/notices/ /usr/share/doc/librespeed-cli/
COPY --from=librespeed-build --chown=root:root /out/dependency-licenses/ /usr/share/doc/librespeed-cli/dependency-licenses/
COPY --from=librespeed-build --chown=root:root /out/source/ /opt/multispeed/release-artifacts/
COPY --from=frontend-build --chown=root:root /out/dependency-licenses/ /usr/share/doc/multispeed/third-party/npm/
COPY --from=backend-build --chown=root:root /out/dependency-licenses/ /usr/share/doc/multispeed/third-party/go/
COPY --chown=root:root LICENSE THIRD_PARTY_NOTICES.md /usr/share/doc/multispeed/

RUN set -eux; \
    tar --sort=name --mtime='UTC 1970-01-01' --owner=0 --group=0 --numeric-owner \
      -C /usr/share/doc \
      -cf /opt/multispeed/release-artifacts/multispeed-third-party-licenses.tar \
      multispeed/LICENSE \
      multispeed/THIRD_PARTY_NOTICES.md \
      multispeed/third-party \
      librespeed-cli/COPYING \
      librespeed-cli/COPYING.LESSER \
      librespeed-cli/dependency-licenses; \
    gzip -n /opt/multispeed/release-artifacts/multispeed-third-party-licenses.tar; \
    cd /opt/multispeed/release-artifacts; \
    sha256sum multispeed-third-party-licenses.tar.gz > multispeed-third-party-licenses.tar.gz.sha256; \
    chmod 0755 /usr/local/bin/multispeed /usr/local/bin/librespeed-cli; \
    chmod -R a-w /usr/local/bin /usr/share/doc/multispeed /usr/share/doc/librespeed-cli /opt/multispeed/release-artifacts

ENV APP_LISTEN_ADDR=127.0.0.1:8787 \
    APP_DATA_DIR=/data \
    APP_LOG_LEVEL=INFO \
    APP_SHUTDOWN_TIMEOUT=20s \
    LIBRESPEED_BINARY=/usr/local/bin/librespeed-cli \
    OOKLA_BINARY=/data/providers/ookla/speedtest \
    APP_ALLOW_OOKLA_BINARY_UPLOAD=false \
    APP_METRICS_ENABLED=false \
    ACCEPT_OOKLA_EULA=false

USER 10001:10001
WORKDIR /data
VOLUME ["/data"]

ENTRYPOINT ["/usr/local/bin/multispeed"]
