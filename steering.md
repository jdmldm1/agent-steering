# Engineering standards

These apply to every project. A project's own instructions win where they conflict.

## Code

- Write concise, well-organized code that a person can read top to bottom. Use clear names, small focused functions and the project's existing patterns.
- Make the smallest change that fully solves the problem. No speculative abstractions, dead code or unrelated refactors.
- Do not add code comments unless they are critical: a non-obvious constraint, workaround or safety hazard. Never narrate what code does. Required tool directives and license headers are fine.
- Do not create or expand markdown files unless the user explicitly asks. The one exception is a root `README.md`: keep it short (what it is, how to run it), ideally with screenshots.

## Security

- Validate untrusted input at the boundary. Use parameterized queries, contextual output encoding and argument arrays instead of shell strings.
- Never commit, log or hardcode secrets. Use least privilege for tokens, users, containers and CI permissions.
- Enforce authentication and authorization on the server. Keep TLS verification on and use standard crypto libraries.

## Definition of done

New or changed code is complete only when all of these hold:

1. It follows current best practices for its language and has had a security review of the diff.
2. Unit tests cover all new and changed behavior, including errors and edge cases, and the full suite passes. Fix the cause of a failure; never weaken or skip a test to get a pass.
3. End-to-end tests cover critical user flows where practical.
4. The formatter, linter, static analysis and scans below pass for every language touched. Fix findings; a suppression must be narrow and carry a reason.
5. Dependencies touched by the project are updated to the latest stable compatible versions where possible, with lockfiles committed and tests rerun. Leave out an upgrade that breaks things or needs a large migration, and say so.
6. The final report states which checks ran and their results, and names any that were skipped and why.

Use the project's configured tools first; the lists below are defaults, not a reason to add a second tool for the same job. If a tool is missing, run it from a version-pinned container or a temporary install. Ask before installing anything globally. Never claim a check passed if it did not run.

## Scans for every repository

| Purpose | Tool |
| --- | --- |
| Secrets | `gitleaks git` for history, `gitleaks dir .` for uncommitted files |
| Static security analysis | `semgrep scan --config p/default --metrics=off --error` |
| Dependency vulnerabilities | `trivy fs --scanners vuln .` or `osv-scanner`, plus the language's own audit tool |
| Code quality and coverage | SonarQube, when the project has it configured or a server is available |
| Infrastructure misconfiguration | `trivy config .` |
| GitHub Actions | `actionlint` and `zizmor` |

For SonarQube, generate the coverage report first, then run `sonar-scanner -Dsonar.qualitygate.wait=true` (use SonarScanner for .NET, Gradle or Maven on those projects). The quality gate must pass. Read the token from `SONAR_TOKEN`, and ask before sending private code to SonarQube Cloud. It complements the language linters and does not replace them.

## Containers

- Use multi-stage builds, minimal base images pinned by digest, a non-root user and a `.dockerignore`. Pass build secrets with secret mounts, never `ARG` or `ENV`.
- Lint: `hadolint Dockerfile`.
- Build the image, then scan the result: `trivy image --severity HIGH,CRITICAL --ignore-unfixed --exit-code 1 <image>`. `grype <image>` is an alternative.
- Fix findings by updating the base image or package. Report HIGH or CRITICAL findings that have no fix.

## Languages

### Go
- Wrap errors with `%w`, pass `context.Context` first, and give every goroutine a way to stop. Set timeouts on HTTP clients and servers.
- Check: `gofmt`, `go vet ./...`, `golangci-lint run` (v2, configured in `.golangci.yml`; keep the default linters and enable `gosec`), `govulncheck ./...`.
- Test: table-driven tests with `go test -race ./...`.
- Update: `go get -u ./... && go mod tidy`.

### TypeScript and JavaScript
- Use TypeScript `strict` for new code. Avoid `any`, handle every promise, and validate external data at runtime. Never use `eval`.
- Check: Prettier, ESLint with `typescript-eslint`, `tsc --noEmit`, `npm audit` (or the project's package manager equivalent).
- Test: Vitest or the existing runner; Playwright for end-to-end.
- Update: `npm outdated`, `npm update`; review major versions individually.

### React
- Keep components small and pure. Derive state instead of syncing it with effects. Avoid `dangerouslySetInnerHTML`.
- Check: `eslint-plugin-react-hooks` and `eslint-plugin-jsx-a11y`.
- Test: React Testing Library, asserting what the user sees.

### Svelte
- Follow the project's Svelte version; use runes in Svelte 5. Avoid `{@html}` on untrusted content.
- Check: `svelte-check`, `eslint-plugin-svelte`, `prettier-plugin-svelte`.
- Test: Vitest with Svelte Testing Library.

### HTML and CSS
- Use semantic, keyboard-accessible, responsive markup. Reuse design tokens and set a Content Security Policy.
- Check: `html-validate`, `stylelint`.
- Test: Playwright with `@axe-core/playwright`.

### Python
- Type-hint public functions, use `pathlib` and context managers, and isolate dependencies in a virtual environment. Never unpickle untrusted data or use `shell=True` with input.
- Check: `ruff format --check`, `ruff check`, `mypy` or `pyright`, `bandit -r <source>`, `pip-audit`.
- Test: `pytest` with coverage.

### Rust
- Return `Result` instead of panicking outside tests. Avoid `unsafe`; when unavoidable, document its invariants.
- Check: `cargo fmt --check`, `cargo clippy --all-targets --all-features -- -D warnings`, `cargo audit`, `cargo deny check`.
- Test: `cargo test --all-features`.
- Update: `cargo update`.

### Kotlin and Java (Android)
- Kotlin: prefer immutable data, structured concurrency and null safety without `!!`. Java: use try-with-resources and avoid returning null.
- Keep the main thread free, request minimal permissions, leave components unexported by default, and keep signing keys out of the repository.
- Check: `./gradlew lint`; `ktlint` and `detekt` for Kotlin; Error Prone or SpotBugs for Java.
- Test: `./gradlew test`; Compose UI tests or Espresso through `connectedCheck`.
- Update: Gradle version catalog and wrapper.

### C# and .NET
- Enable nullable reference types. Use async end to end, dispose resources, and keep WPF logic in testable view models.
- Check: `dotnet format --verify-no-changes`, `dotnet build -warnaserror` with .NET analyzers enabled, `dotnet list package --vulnerable --include-transitive`.
- Test: `dotnet test`.
- Update: `dotnet list package --outdated`.

### C++ and CMake
- Use modern C++ with RAII and smart pointers, no owning raw pointers, and bounds-safe access. Use target-based CMake.
- Check: `clang-format --dry-run --Werror`, `clang-tidy`, `cppcheck`, and compiler warnings as errors.
- Test: `ctest --output-on-failure`, including an AddressSanitizer and UndefinedBehaviorSanitizer build where supported.

### Shell
- Use `set -eu` (plus `pipefail` in Bash), quote expansions, and create temporary files with `mktemp`. Make scripts safe to rerun.
- Check: `shellcheck`, `shfmt -d`.
- Test: `bats`.

### PowerShell and Batch
- Use `Set-StrictMode -Version Latest`, `$ErrorActionPreference = 'Stop'`, approved verbs and validated parameters. Check `$LASTEXITCODE` after native commands. Avoid `Invoke-Expression`.
- Keep Batch files as thin launchers and put logic in PowerShell.
- Check: `Invoke-ScriptAnalyzer -Recurse -Path .`.
- Test: Pester 5.

### SQL and PL/pgSQL
- Use parameterized queries, explicit columns, constraints and least-privilege roles. Make migrations transactional and backward compatible, and get approval before destructive ones.
- Check: `sqlfluff lint`; `squawk` for PostgreSQL migrations.
- Test: run migrations and queries against a disposable database; `pgTAP` for functions.

### GraphQL
- Authorize in resolvers or below, limit query depth and cost, and batch loads to avoid N+1 queries.
- Check: `@graphql-eslint/eslint-plugin`; regenerate typed clients after schema changes.

### Terraform and HCL
- Pin provider and module versions, commit the lock file, and keep secrets out of state where possible. Never apply without approval.
- Check: `terraform fmt -check -recursive`, `terraform validate`, `tflint --recursive`, `trivy config .`.
- Test: `terraform test` and review of `terraform plan`.

### Helm, Kubernetes and YAML
- Set resource requests and limits, probes, and a restrictive `securityContext`: non-root, no privilege escalation, dropped capabilities. Pin image versions and reference secrets, never inline them.
- Check: `yamllint` (not on Helm templates), `helm lint --strict`, `helm template . | kubeconform -strict -ignore-missing-schemas`, `kube-linter lint .`.
- Test: `helm unittest`; install into a disposable kind cluster for end-to-end.

### Windows installers (Inno Setup, WiX)
- Install per user unless elevation is required, and sign releases when a certificate is available.
- Check: compile with no warnings.
- Test: silent install, upgrade and uninstall in a disposable environment.
