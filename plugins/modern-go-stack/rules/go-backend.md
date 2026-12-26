---
trigger: glob
globs: "**/*.go, **/go.mod, **/go.sum"
description: Stdlib-first Go backend guardrails, CGO_ENABLED=0 static binaries, pure-Go SQLite, HTTP security, and verification gates.
---

# Go Backend & Single-Binary Guardrails

## 1. Single Static Binary & Stdlib-First

- **Pure Go Static Builds (`CGO_ENABLED=0`)**: Build single static binaries with `CGO_ENABLED=0 go build -trimpath -ldflags="-s -w"`. Embed templates and static assets via `//go:embed` instead of runtime asset bundles or sidecar Node.js processes.
- **Stdlib First**: Prefer `net/http` (Go 1.22+ method/pattern routing with `r.PathValue`, `http.CrossOriginProtection`), `html/template`, `embed`, `crypto/pbkdf2`, `log/slog`, `context`, and `errors` over web frameworks or ORMs for internal CRUD/RBAC services and local utilities.
- **Dependency Hygiene**: Keep `go.mod` minimal, avoid CGo and copyleft dependencies, and maintain `NOTICE` + `THIRD_PARTY_LICENSES/` when third-party modules or embedded assets are bundled.

## 2. Persistence & HTTP Hardening

- **Pure-Go Embedded SQLite**: Use `modernc.org/sqlite` with WAL mode, foreign keys enabled, parameterized queries only, and online `VACUUM INTO` backups. Separate immutable audit logs from mutable state when auditing is required.
- **HTTP & Localhost Security**: Configure `ReadHeaderTimeout`, `IdleTimeout`, and graceful shutdown via `signal.NotifyContext`. For server-rendered HTML, use `<form method="POST">` with PRG (`303 See Other`), `http.CrossOriginProtection`, strict CSP (`script-src 'none'`), and `X-Frame-Options: DENY`. For localhost tools, bind to `127.0.0.1` / `::1` and enforce `Host` allowlists plus `Sec-Fetch-Site` / `Sec-Fetch-Dest` checks.

## 3. Verification Gate

Run `test -z "$(gofmt -l .)"`, `go vet ./...`, `CGO_ENABLED=1 go test -race -count=1 ./...`, `go run golang.org/x/vuln/cmd/govulncheck@latest ./...`, and `CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" ./cmd/<app>`.
