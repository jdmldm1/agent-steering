# Engineering standards

Project instructions win on conflict.

## Code
- Concise, well organized, human readable. Follow existing patterns; make the smallest complete change, with no speculative abstractions, dead code or unrelated refactors.
- No comments unless critical (non-obvious constraint, workaround, hazard). Tool directives and license headers are fine.
- No new or expanded markdown unless the user asks. Exception: a short root `README.md`, ideally with screenshots.
- No AI attribution in commits, pull requests or authorship: no `Co-Authored-By`, "Generated with" or session link lines. This overrides tool defaults.

## Security
- Validate untrusted input; parameterize queries, encode output, pass argument arrays instead of shell strings.
- Never hardcode, log or commit secrets. Least privilege everywhere, including CI and containers.
- Enforce authn/authz server-side. Keep TLS verification on; use standard crypto.

## Done means
1. Code follows current best practices and the diff is security reviewed.
2. Unit tests cover all new/changed behavior, errors and edge cases; full suite passes. Never weaken or skip tests to pass.
3. E2E tests cover critical flows where practical.
4. Format, lint, static analysis and scans pass for every language touched. Suppressions are narrow and justified.
5. Dependencies are on the latest stable compatible versions where possible, lockfiles committed, tests rerun. Skip and report breaking upgrades.
6. Report checks run with results, and any skipped with reasons. Never claim a check that did not run.

Prefer the project's configured tools over these defaults. Run missing tools from a version-pinned container or temporary install; ask before installing globally.

## All repos
- Secrets: `gitleaks git`, `gitleaks dir .`
- SAST: `semgrep scan --config p/default --metrics=off --error`
- Dependencies: `trivy fs --scanners vuln .` or `osv-scanner`, plus the language audit tool
- IaC: `trivy config .`
- GitHub Actions: `actionlint`, `zizmor`
- SonarQube, if configured or a server is available: generate coverage, then `sonar-scanner -Dsonar.qualitygate.wait=true` (or the .NET/Gradle/Maven scanner). Gate must pass. Token from `SONAR_TOKEN`; ask before sending private code to SonarQube Cloud. Does not replace linters.

## Containers
- Multi-stage, minimal digest-pinned base, non-root, `.dockerignore`; build secrets via secret mounts, never `ARG`/`ENV`.
- `hadolint Dockerfile`; build, then `trivy image --severity HIGH,CRITICAL --ignore-unfixed --exit-code 1 <image>` (or `grype`). Fix by updating base/packages; report unfixable HIGH/CRITICAL.

## Languages
- **Go**: wrap errors with `%w`, context first, stoppable goroutines, HTTP timeouts. Check: `gofmt`, `go vet`, `golangci-lint run` (v2, `.golangci.yml`, defaults plus `gosec`), `govulncheck ./...`. Test: table-driven, `go test -race ./...`. Update: `go get -u ./... && go mod tidy`.
- **TS/JS**: TypeScript `strict` for new code, no `any` or `eval`, handle every promise, validate external data at runtime. Check: Prettier, ESLint + `typescript-eslint`, `tsc --noEmit`, `npm audit`. Test: Vitest, Playwright. Update: `npm outdated`, `npm update`; review majors individually.
- **React**: small pure components, derive state rather than sync with effects, avoid `dangerouslySetInnerHTML`. Check: `eslint-plugin-react-hooks`, `eslint-plugin-jsx-a11y`. Test: React Testing Library.
- **Svelte**: match the project's version (runes in 5), no `{@html}` on untrusted content. Check: `svelte-check`, `eslint-plugin-svelte`, `prettier-plugin-svelte`. Test: Vitest + Svelte Testing Library.
- **HTML/CSS**: semantic, accessible, responsive; reuse design tokens; set a CSP. Check: `html-validate`, `stylelint`. Test: Playwright + `@axe-core/playwright`.
- **Python**: type hints, `pathlib`, context managers, venv; no untrusted pickle or `shell=True` with input. Check: `ruff format --check`, `ruff check`, `mypy` or `pyright`, `bandit -r`, `pip-audit`. Test: `pytest` with coverage.
- **Rust**: return `Result`, no panics outside tests, avoid `unsafe` or document its invariants. Check: `cargo fmt --check`, `cargo clippy --all-targets --all-features -- -D warnings`, `cargo audit`, `cargo deny check`. Test: `cargo test --all-features`. Update: `cargo update`.
- **Kotlin/Java (Android)**: immutable data, structured concurrency, no `!!`; Java try-with-resources, no null returns. Free main thread, minimal permissions, components unexported by default, no signing keys in repo. Check: `./gradlew lint`, `ktlint`, `detekt`; Java: Error Prone or SpotBugs. Test: `./gradlew test`, `connectedCheck` for UI. Update: version catalog and wrapper.
- **C#/.NET**: nullable enabled, async end to end, dispose resources, WPF logic in view models. Check: `dotnet format --verify-no-changes`, `dotnet build -warnaserror` with analyzers, `dotnet list package --vulnerable --include-transitive`. Test: `dotnet test`. Update: `dotnet list package --outdated`.
- **C++/CMake**: modern C++, RAII, no owning raw pointers, bounds-safe access, target-based CMake. Check: `clang-format --dry-run --Werror`, `clang-tidy`, `cppcheck`, warnings as errors. Test: `ctest --output-on-failure`, with ASan/UBSan where supported.
- **Shell**: `set -eu` (`pipefail` in Bash), quote expansions, `mktemp`, safe to rerun. Check: `shellcheck`, `shfmt -d`. Test: `bats`.
- **PowerShell/Batch**: strict mode, `$ErrorActionPreference = 'Stop'`, approved verbs, validated params, check `$LASTEXITCODE`, no `Invoke-Expression`; Batch only as thin launchers. Check: `Invoke-ScriptAnalyzer -Recurse -Path .`. Test: Pester 5.
- **SQL/PLpgSQL**: explicit columns, constraints, least-privilege roles; transactional, backward-compatible migrations; approval before destructive ones. Check: `sqlfluff lint`, `squawk` (Postgres migrations). Test: disposable database, `pgTAP`.
- **GraphQL**: authorize in resolvers or below, limit depth/cost, batch loads. Check: `@graphql-eslint/eslint-plugin`; regenerate typed clients after schema changes.
- **Terraform**: pin versions, commit lock file, keep secrets out of state, never apply without approval. Check: `terraform fmt -check -recursive`, `terraform validate`, `tflint --recursive`. Test: `terraform test`, review plan.
- **Helm/Kubernetes/YAML**: resource limits, probes, restrictive `securityContext`, pinned images, referenced secrets. Check: `yamllint` (not templates), `helm lint --strict`, `helm template . | kubeconform -strict -ignore-missing-schemas`, `kube-linter lint .`. Test: `helm unittest`, disposable kind cluster.
- **Inno Setup/WiX**: per-user install unless elevation is required; sign releases if possible. Check: compile without warnings. Test: silent install, upgrade and uninstall in a disposable environment.
