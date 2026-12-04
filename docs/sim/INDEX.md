# SIM Index

All records live in `SIM.json` (state), `SESSIONS.md` (S-*), `FAILURES.jsonl` (F-*),
`SUCCESSES.jsonl` (V-*), `OPEN-ISSUES.md` (O-*).

| ID | Type | Topic | Status | Key lesson |
| --- | --- | --- | --- | --- |
| S-001 | session | Stage 0 audit + architecture/license docs pushed | done | Repo went public → hosted runners free; macOS CI automatic (R3 closed). |
| S-002 | session | Ratified Stage 1 decisions + ADRs 0001–0003 pushed | done | D8 amended to GPL-3.0 by owner decision. |
| S-003 | session | Import tooling v1 pushed + full dry-run validation | done | Overlay+patches converge byte-identically; non-FF guard proven. |
| S-004 | session | CI trio corrected (11 requirements) + validated 46/46 | delivered locally | Env-steered workdir and rerun fragility eliminated; GITHUB_TOKEN doc fixed. |
| S-005 | session | Repo re-inspection, provenance re-verification, pushes, import execution observed | done | Pushing the workflow file is itself the import trigger (by design). |
| F-001 | failure (expected) | Dry-run push with dummy token | as designed | Push path exercised; only auth differed. |
| F-002 | failure (expected) | Non-FF refusal induced in dry-run | guard worked | No-force-push property proven, not assumed. |
| F-003 | doc-fact error | GITHUB_TOKEN "cannot trigger pull_request workflows" claim | corrected | PRs from GITHUB_TOKEN do emit events; runs start approval-required. |
| F-004 | provenance-record error | Commit hash transposed in task record (`38eb6e2`) | caught pre-push | Always verify recorded provenance against live upstream before relying on it. |
| V-001 | validation | Import dry-run, full pipeline | pass | 1,453 files, patches clean, sanity green, idempotent second run. |
| V-002 | validation | CI trio validation (11 corrections) | pass | 46/46 assertions, bash -n, rm_safe behavioral 7/7. |
| V-003 | validation | Action pin SHAs vs upstream tags | pass | 5/5 verified (checkout v7.0.1, setup-java v6.1.0, setup-gradle v6.4.0, upload-artifact v7.0.2, setup-android v4.0.4). |
| V-004 | validation | Upstream provenance triple | pass | Commit `feadad5e1e2bf638be6e2ca317d11657b09d4596`, tag object `aa2fd412…`, archive SHA `5707c207…` all live-verified. |
| V-005 | validation | Full-history security audit | pass | 41 objects, zero credential patterns, fsck clean (2026-12-01). |
| O-001 | open | Import PR awaiting owner review/merge | open | Merge requires explicit owner approval. |
| O-002 | open | PR workflow runs approval-required (GITHUB_TOKEN) | open | Owner must approve runs on the import PR before they execute. |
| O-003 | open | actionlint/shellcheck unavailable in sandbox | open | PyYAML + assertions + bash -n used instead; expression-level lint not done. |
| O-004 | open | CI no-op until import merges (gradlew guard) | open | No build artifacts before the import lands — deliberate, false-failure-free. |
| O-005 | open | workflow_dispatch unavailable until workflow reaches main | open | Push trigger is the authoritative path meanwhile. |
| O-006 | open | Intel 13.7.8 runtime smoke test (R6) | open | Owner-side device test, Stage 12. |
