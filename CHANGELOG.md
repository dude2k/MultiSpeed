# Changelog

All notable changes to MultiSpeed are documented here. The project follows [Semantic Versioning](https://semver.org/spec/v2.0.0.html), and dates use ISO 8601.

## [Unreleased]

## [1.2.7] - 2026-12-22

### Security

- Update the bundled LibreSpeed CLI to `golang.org/x/net` v0.64.0 for CVE-2026-97044 and CVE-2026-97047. Custom CLI builds now need the `+multispeed.dns2.xnet064` compatibility marker.
- Update the Debian `login` and `passwd` packages in the runtime image for CVE-2026-150246.
- Update the frontend development tools to `semver` 6.3.2 and 7.8.6 for GHSA-rfgr-cjwv-66j6.

### Fixed

- Compare frontend files by checksum when refreshing Dependabot builds so that the embedded page always references the current JavaScript files.

### Changed

- Refresh 18 frontend dependencies, rebuild the embedded assets, and update the pinned CodeQL actions.

## [1.2.6] - 2026-12-14

### Security

- Build MultiSpeed and the bundled LibreSpeed CLI with Go 1.26.12 to address Go standard-library security advisories. Use the same toolchain for CI, security scans, and end-to-end testing.
- Pin the frontend toolchain's `cross-spawn` dependency to 7.1.1 to address CVE-2026-137197.
- Install the patched Debian glibc and util-linux packages in the runtime image to address CVE-2026-136270 and CVE-2026-53613.

### Changed

- Update SQLite to 1.64.0, refresh the frontend dependencies and embedded assets, and update the pinned Node.js setup and CodeQL actions.

## [1.2.5] - 2026-12-03

### Security

- Pin the build-time `cross-spawn` dependency to 7.1.0 and update `minimatch` to 11.0.10 to address command-injection, pattern-escaping, and memory-exhaustion advisories in the frontend toolchain.
- Refresh the pinned Debian runtime image and install the patched PAM, Zstandard, and zlib packages to resolve the container scan findings.

### Changed

- Consolidate the pending frontend, SQLite 1.62.0, and GitHub Actions updates, including `@hookform/resolvers` 7.0.6, jsdom 31.0.0, Vite 8.4.0, and Vitest 5.1.2.
- Regenerate the embedded frontend and synchronize the application and OpenAPI version metadata.

### Fixed

- Replace the deprecated ECharts `containLabel` setting with the corresponding outer-bounds options on the dashboard, statistics, and comparison pages, restoring compatibility with the updated lint checks while retaining space for axis labels.

## [1.2.4] - 2026-11-12

### Changed

- Consolidate the pending frontend, SQLite 1.61.1, and GitHub Actions updates, including `@hookform/resolvers` 6.0.0, React Router 8.5.1, Vite 8.3.6, and Vitest 5.1.0.
- Regenerate the embedded frontend for the combined dependency updates and synchronize the application and OpenAPI version metadata.

### Security

- Upgrade the LibreSpeed overlay to `golang.org/x/net` 0.62.0 and require the `multispeed.dns2.xnet062` compatibility marker, rejecting older vulnerable replacement binaries.
- Refresh the pinned Debian runtime image and explicitly upgrade APT and its runtime library to address the container scan findings.
- Pin the build-time `minimatch` dependency to 11.0.7 to fix glob-pattern denial-of-service advisories in the lint dependency tree.
- Upgrade the build and test toolchain to Go 1.26.11 to fix the reachable HTTP server vulnerability GO-2026-6859.

## [1.2.3] - 2026-10-25

### Changed

- Upgrade the SQLite driver (`modernc.org/sqlite`) to 1.61.0, its matching `modernc.org/libc` runtime to 1.79.0, and the associated Go dependencies.

## [1.2.2] - 2026-10-25

### Security

- Upgrade the Go build and test toolchain to 1.26.10 to fix reachable standard-library vulnerabilities in HTTP, TLS, and certificate validation.
- Upgrade the LibreSpeed overlay to `golang.org/x/net` 0.61.0 and require the `multispeed.dns2.xnet061` compatibility marker, rejecting older vulnerable replacement binaries.
- Refresh pinned Node.js and Debian images, use Node.js 24.22.1, and install the patched Debian Perl runtime package.
- Update vulnerable frontend and build-tool dependencies, including Vite, Vitest, Zod, Undici, source-map-js, and brace-expansion.

### Changed

- Consolidate the pending Go, npm, and GitHub Actions updates, including SQLite 1.60.1, Prometheus client 1.25.0, and Vitest 5.0.5.
- Regenerate the embedded frontend and synchronize the development, test, and release build baselines.

### Fixed

- Include the visible logo text and EN/DE language codes in accessible names so speech control and screen readers can identify the controls consistently in both interface languages.

## [1.2.1] - 2026-09-18

### Added

- Add anonymized interface previews and reusable transparent wordmark and square logo assets to the project documentation.

### Changed

- Refresh Go, npm, and GitHub Actions dependencies, including `modernc.org/sqlite` 1.58.0 and Vitest 4.1.11.

### Fixed

- Publish a GitHub release only after the release image and its security and compliance artifacts have been published successfully.
- Keep automated Dependabot frontend-asset refreshes scoped to embedded assets and handle builds that produce no asset changes.
- Install the patched Debian PCRE2 runtime package required by the container vulnerability gate.

### Security

- Override the build-time `js-yaml` dependency to 4.3.2 and update `nanoid` to 3.3.18 to address CPU-exhaustion advisories in the frontend toolchain.

## [1.2.0] - 2026-08-18

### Added

- Add a persisted German/English UI switch, including translated application navigation, page framing, shared feedback states, dialogs, and notifications.

## [1.1.0] - 2026-08-17

### Added

- Add opt-in Prometheus metrics for HTTP traffic and persisted application state at `/metrics`.
- Generate frontend API models from OpenAPI and enforce generated-contract drift in CI.
- Run automated WCAG A/AA accessibility scans across the primary operator pages.

### Changed

- Reject malformed boolean environment values instead of silently treating them as false.
- Automatically refresh committed frontend assets for eligible same-repository Dependabot npm pull requests through a privilege-separated workflow.

### Security

- Upgrade the build toolchain to Go 1.26.6 and the patched LibreSpeed overlay to `golang.org/x/net` v0.56.0.

## [1.0.4] - 2026-08-11

### Fixed

- Give Ookla CLI provider-availability checks, discovery, and tests writable runtime homes beneath `/data/providers/ookla/runtime`, isolated by selected interface/source path, instead of allowing the non-root CLI to attempt writes below `/nonexistent/.config`.
- Serialize Ookla CLI state access per WAN path, reject symlinked state directories, and constrain managed binary replacement to the documented `/data/providers/ookla/speedtest` target.

### Security

- Require explicit trusted-host entries for DNS hostnames even on wildcard listeners while continuing to accept concrete unicast IP addresses used by private-network deployments.
- Publish complete production dependency license and notice bundles plus the exact patched LibreSpeed corresponding source, build inputs, license texts, hashes, SBOM, and attestations with each release.

### Changed

- Require renewed Ookla terms acknowledgement under the new MultiSpeed internal review marker. The marker is not an Ookla document version and does not detect vendor-document changes automatically.
- Document that the technical gate authorizes MultiSpeed to pass `--accept-license` and `--accept-gdpr`; it is not a license grant, and deployments outside the express personal-computer/non-commercial scope require separate written authorization.
- Use a neutral MultiSpeed identifier for Cloudflare edge requests and add persistent provider trademark attribution and non-affiliation notices.

### Documentation

- Document the supported Unraid/direct-GHCR deployment, including host networking, the image's default `10001:10001` runtime identity, writable `/data` ownership, first-run interface verification, and upgrade persistence.
- Clarify that managed Ookla upload remains disabled until `APP_ALLOW_OOKLA_BINARY_UPLOAD=true` is set, requires a recorded terms acknowledgement and writable managed file path, and is limited to two attempts per client per hour.
- Add managed-upload troubleshooting, explicit backup coverage for the separate Ookla executable, privacy/data-flow guidance, and the exact current rate-limit contract.

## [1.0.3] - 2026-08-10

### Added

- Add an explicit, deployment-opted-in UI/API flow for atomically validating and persistently installing a separately obtained Linux amd64 Speedtest by Ookla executable.

## [1.0.2] - 2026-08-09

### Fixed

- Allow accepted Ookla tasks to be saved before the separately installed CLI is available, while keeping validation and execution fail-closed.
- Render System Information when a detected interface has no addresses instead of crashing the page.
- Prevent the final task-wizard transition from implicitly submitting an enabled Ookla task before the operator chooses to create it.

## [1.0.1] - 2026-08-09

### Fixed

- Plot dashboard throughput on a proportional time axis and keep each task's measurements independent from unrelated task timestamps.
- Accept valid LAN hostnames and unicast IPs without a per-host allowlist when listening on `0.0.0.0` or `[::]`.

## [1.0.0] - 2026-08-09

### Added

- Initial modular-monolith implementation of the Go API, scheduler, execution pipeline, SQLite persistence, and embedded React interface.
- Independent tasks with per-task provider, target, schedule, timezone, interface, source address, route profile, timeout, jitter, and overlap settings.
- Read-only Linux interface discovery and fail-closed route-profile validation.
- Native Cloudflare edge measurements, bundled LibreSpeed CLI v1.0.13 integration, and optional externally supplied Ookla adapter.
- Raw and aggregated statistics, comparison, export, backup, retention, system information, and SSE endpoints.
- Strict, versioned configuration export and atomic import for settings, tasks, and route profiles without transferring result history or EULA acceptance.
- Hardened single-service Docker deployment for `linux/amd64`.
- Pinned CI, security scanning, SBOM, release, provenance, and GHCR workflows.
- Architecture, networking, provider, API, deployment, development, backup, security, and contribution documentation.
- Persisted, revocable Ookla EULA acknowledgement in Settings with an explicit confirmation gate and acceptance timestamp.

### Fixed

- Pass only the validated source IP to Ookla CLI 1.2.0.84 instead of combining its mutually exclusive `--interface` and `--ip` options.
- Normalize LibreSpeed CLI v1.0.13 JSON throughput from its observed Mbit/s wire values into integer bit/s.
- Preserve Cloudflare upload transfer time instead of subtracting request-body receipt time, and avoid double-counting overlapping Server-Timing metrics.

### Security

- Loopback process default, same-origin mutation checks, restrictive browser headers, request/output bounds, execution/discovery rate limits, and sanitized diagnostics.
- All-request trusted-Host enforcement protects the unauthenticated listener from DNS rebinding.
- Custom LibreSpeed base URLs require an exact deployment-owned allowlist entry; authorized runs use source-bound DNS, pin the CLI to the pre-resolved IP:port set, and reject redirects before follow-up requests.
- Result pagination avoids request-derived allocation capacity and fails safely for extreme page numbers; statistics cap input rows, materialized points, group cardinality, dimension size, and filter lists.
- React Router was upgraded to 8.3.0 to remediate GHSA-qwww-vcr4-c8h2.
- `modernc.org/sqlite` was upgraded to 1.56.0 for the upstream SQLite 3.53.3 journal-rollback data-corruption fix.
- The LibreSpeed `multispeed.dns2.xnet055` overlay binds UDP and TCP DNS resolution to the selected WAN source address, pins authorized custom runs against DNS rebinding and cross-origin redirects, upgrades `golang.org/x/net` to v0.55.0, and rejects unpatched replacement executables.
- CI, security, and pre-publication image scans use Trivy 0.73.0.
- Non-root read-only container with all capabilities dropped and `no-new-privileges`.
- Ookla Speedtest CLI is never downloaded or redistributed by the project image; in-app acceptance remains separate from installation and licensing permission.

[Unreleased]: https://github.com/dude2k/MultiSpeed/compare/v1.2.7...HEAD
[1.2.7]: https://github.com/dude2k/MultiSpeed/compare/v1.2.6...v1.2.7
[1.2.6]: https://github.com/dude2k/MultiSpeed/compare/v1.2.5...v1.2.6
[1.2.5]: https://github.com/dude2k/MultiSpeed/compare/v1.2.4...v1.2.5
[1.2.4]: https://github.com/dude2k/MultiSpeed/compare/v1.2.3...v1.2.4
[1.2.3]: https://github.com/dude2k/MultiSpeed/compare/v1.2.2...v1.2.3
[1.2.2]: https://github.com/dude2k/MultiSpeed/compare/v1.2.1...v1.2.2
[1.2.1]: https://github.com/dude2k/MultiSpeed/compare/v1.2.0...v1.2.1
[1.2.0]: https://github.com/dude2k/MultiSpeed/compare/v1.1.0...v1.2.0
[1.1.0]: https://github.com/dude2k/MultiSpeed/compare/v1.0.4...v1.1.0
[1.0.4]: https://github.com/dude2k/MultiSpeed/compare/v1.0.3...v1.0.4
[1.0.3]: https://github.com/dude2k/MultiSpeed/compare/v1.0.2...v1.0.3
[1.0.2]: https://github.com/dude2k/MultiSpeed/compare/v1.0.1...v1.0.2
[1.0.1]: https://github.com/dude2k/MultiSpeed/compare/v1.0.0...v1.0.1
[1.0.0]: https://github.com/dude2k/MultiSpeed/releases/tag/v1.0.0
