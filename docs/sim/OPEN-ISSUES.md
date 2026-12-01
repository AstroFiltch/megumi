# SIM Open Issues

| ID | Issue | Status | Evidence / next |
| --- | --- | --- | --- |
| O-001 | Import PR (`import/mihon-v0.21.3` → `develop`) awaiting owner review and merge | OPEN — owner gate | PR body carries the full provenance triple and review checklist; merge only on explicit owner approval (binding rule). |
| O-002 | `pull_request` runs on the import PR start in an approval-required state (PR created with GITHUB_TOKEN) | OPEN — owner gate | Owner with write access approves the runs; without approval, pre-merge verification rests on the import sanity suite + API-level review of the PR tree (per amended ADR-0002). |
| O-003 | actionlint and shellcheck unavailable in the sandbox | OPEN | Expression-level workflow lint and shell lint not performed; mitigations: PyYAML parse + 46 semantic assertions + `bash -n` + isolated behavioral test of the guard block. If a mis-typed expression exists it will surface as a run-time workflow error, not a silent success. |
| O-004 | CI is a deliberate no-op until the import merges (all build steps gated on `hashFiles('gradlew')`) | OPEN (by design) | Prevents false failures on docs pushes; first real artifacts only after the import PR merges. |
| O-005 | `workflow_dispatch` for import-upstream.yml unavailable until the file exists on `main` (default branch) | OPEN (accepted) | Push trigger is authoritative; dispatch works only on develop after the file reaches main. |
| O-006 | Intel 13.7.8 runtime verification (R6) requires an owner-side device test | OPEN — Stage 12 | macos-15-intel builds with deployment target per ADR-0001; real Intel 13.7.8 smoke test before any release claim. |
| O-007 | Post-import full-history security audit | SCHEDULED | Re-run the audit after the import PR merges: +~1,450 upstream files arrive; scan before any release tag. |
| O-008 | Stage 1 §33 report pending | BLOCKED on O-001 | Ten owner-required items with evidence, incl. Android/Intel/Apple-Silicon build results; then explicit `CONTINUE`. |
