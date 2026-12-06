---
trigger: glob
globs: "**/*.go, **/go.mod, **/go.sum"
description: Stdlib-first Go backend invariants, CGO_ENABLED=0 static builds, pure-Go SQLite persistence, HTTP security boundaries, and verification gates.
---

# Go Backend & Single-Binary Guardrails

## 1. Single Static Binary & Stdlib-First Architecture

- **Pure Go Static Builds (`CGO_ENABLED=0`)**: Target single static executables compiled with `CGO_ENABLED=0 go build -trimpath -ldflags="-s -w"`. Embed frontend templates and static assets via `//go:embed` rather than requiring runtime asset bundles or sidecar Node.js processes.
- **Standard Library First**: Prefer Go standard library primitives (`net/http` Go 1.22+ method/pattern routing with `r.PathValue`, `http.CrossOriginProtection`, `html/template`, `embed`, `crypto/pbkdf2`, `log/slog`, `context`, `errors`) over web frameworks or ORMs for internal services, CRUD/RBAC apps, and local utilities.
- **Dependency & License Hygiene**: Keep `go.mod` minimal, avoid CGo dependencies unless strictly required, avoid copyleft dependencies, and maintain `NOTICE` and `THIRD_PARTY_LICENSES/` when third-party modules or embedded CSS assets are present.

---

## 2. Persistence & Boundary Security

- **Pure-Go Embedded SQLite**: When embedded persistence is needed without CGo, use `modernc.org/sqlite` with WAL mode, foreign-key enforcement, parameterized SQL queries (never string interpolation), and online `VACUUM INTO` hot backups. Separate immutable audit logs from mutable application state when auditing is required.
- **Explicit Boundary Validation & HTTP Hardening**: Decode untrusted JSON, form payloads, and config files into typed structs with explicit validation. Configure HTTP server timeouts (`ReadHeaderTimeout`, `IdleTimeout`) and graceful shutdown via `signal.NotifyContext`.
- **Server-Rendered & Localhost Security**: For server-rendered HTML interfaces, use standard HTML `<form method="POST">` with PRG (`303 See Other`), `http.CrossOriginProtection`, strict CSP (e.g. `script-src 'none'`), and `X-Frame-Options: DENY`. For localhost-only tools, bind strictly to loopback (`127.0.0.1` / `::1`) and guard against DNS rebinding (`Host` allowlist) and cross-site fetches (`Sec-Fetch-Site` / `Sec-Fetch-Dest`).

---

## 3. Evidence Gate & Verification Protocol

- **Local Ground Truth**: Verify standard library and module APIs via `go doc <pkg>[.<sym>]` before writing code.
- **Full Verification Gate**: Run `test -z "$(gofmt -l .)"`, `go vet ./...`, `CGO_ENABLED=1 go test -race -count=1 ./...` (CGo enabled strictly for the race detector), `go run golang.org/x/vuln/cmd/govulncheck@latest ./...`, and `CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" ./cmd/<app>`.
