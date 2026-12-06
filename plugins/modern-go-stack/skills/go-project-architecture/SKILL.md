---
name: go-project-architecture
description: Lean Go backend workspace blueprint, single static binary layout (cmd/internal/web), pure-Go SQLite and server-rendered HTML conventions, modular .agents/rules splitting, and GitHub Actions CI baseline. Use when scaffolding Go services or trimming bloated AGENTS.md.
compatibility: Go (Current), SQLite (modernc.org/sqlite), GitHub Actions, Antigravity
---

# Go Backend Workspace Architecture Baseline

Minimal, transparent single-binary Go workspace conventions that remain human-maintainable without an AI agent.

## 1. Standard Directory Layout & Modular Rules

Keep Go services organized around standard Go project layout and concise documentation (< 3 KB root `AGENTS.md` + glob-triggered `.agents/rules/`):

- `cmd/<app>/main.go`: Single executable entrypoint, flag/subcommand dispatch, HTTP listener setup, and graceful shutdown.
- `internal/config/`: Environment and config loading with explicit boundary validation.
- `internal/web/` + `web/`: Server-rendered `html/template` handlers, security middleware, and `//go:embed` static assets (`web/embed.go`).
- `internal/db/` (when stateful): Pure-Go SQLite (`modernc.org/sqlite`) connection pooling, embedded SQL migrations, WAL settings, and online `VACUUM INTO` backups.
- `.agents/rules/`: Repository-specific domain invariants only (e.g. `go-rbac-routing.md`, `sqlite-dual-db.md`, `bootstrap-zero-js.md`); universal Go invariants come from `modern-go-stack` and `common-modern-tools`.

Bundled templates under `./resources/`:

- `AGENTS.md` baseline: [lean-go-agents-template.md](./resources/lean-go-agents-template.md)
- `.github/workflows/ci.yml` baseline: [go-ci-workflow-template.yml](./resources/go-ci-workflow-template.yml)

---

## 2. Standard Verification Commands

Humans and agents share the same native Go command sequence without custom wrapper scripts:

```bash
test -z "$(gofmt -l .)"
go vet ./...
CGO_ENABLED=1 go test -race -count=1 ./...
go run golang.org/x/vuln/cmd/govulncheck@latest ./...
CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o bin/<app> ./cmd/<app>
actionlint
```

---

## 3. Dependency, Security & CI Checklist

- Default to `CGO_ENABLED=0` for production binaries and override `CGO_ENABLED=1` solely on the `go test -race` step.
- Verify standard library and dependency signatures locally with `go doc <pkg>[.<sym>]`.
- Pin all GitHub Actions in `.github/workflows/*.yml` to exact SemVer tags (`@vX.Y.Z`) and validate locally with `actionlint` (`0` errors/warnings) before staging.
- Preserve `NOTICE` and `THIRD_PARTY_LICENSES/` whenever third-party modules or embedded assets are bundled.
