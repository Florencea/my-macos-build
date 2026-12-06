# Agent Development Guidelines

Project-specific architecture, domain invariants, and verification commands. Universal principles, CLI rules, Go backend invariants, and communication standards are inherited from `common-modern-tools` and `modern-go-stack`.

## 1. Architecture Map

- `cmd/<app>/`: Single executable entrypoint and graceful shutdown
- `internal/config/`: Runtime configuration loading and boundary validation
- `internal/web/`: Server-rendered HTML handlers and security middleware
- `web/`: Embedded static assets (`web/embed.go`) and HTML5 templates
- `.agents/rules/`: Glob-triggered domain rules specific to this repository
- `.agents/skills/`: On-demand operational runbooks (if needed)

---

## 2. Project Domain Invariants

- **Single Static Binary (`CGO_ENABLED=0`)**: Keep dependencies minimal and embed assets via `//go:embed`.
- **Security Boundaries**: State concrete auth, CSRF, CSP, loopback, or data-scope invariants for this repository.
- **Third-Party Licensing**: Preserve `NOTICE` and `THIRD_PARTY_LICENSES/`; avoid copyleft dependencies.

---

## 3. Verification Commands

Run the full local gate after changes:

```bash
test -z "$(gofmt -l .)"
go vet ./...
CGO_ENABLED=1 go test -race -count=1 ./...
go run golang.org/x/vuln/cmd/govulncheck@latest ./...
CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o bin/<app> ./cmd/<app>
actionlint
```

---

## 4. Git Workflow Restrictions

- Never execute `git commit` or `git push` directly (local commits use interactive signing). Stage verified files with `git add <files>` and output the `git commit -m "..."` command in English for manual execution.
