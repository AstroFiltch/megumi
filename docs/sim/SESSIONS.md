# SIM Sessions

## S-005 — 2026-12-01 (this session): re-inspection, provenance re-verification, CI-trio push, import observed

- Scope: verify live repo state against records; re-verify upstream provenance; push the
  validated CI corrections; observe the import execution; establish docs/sim/.
- Facts observed (live):
  - `develop` @ `3018285f…` ("ci: ADR-0002 CI-driven import tooling…"); `main` @ `b6bf3616…`;
    neither protected; `.github/workflows/` absent from develop before this session's push.
  - develop `scripts/import/import.sh` = blob `c0487ff5` (pre-correction: env-steered
    workdir `MEGUMI_IMPORT_WORK`, unguarded `rm -rf`, no rerun-state detection, no
    no-change guard, no state outputs).
  - Upstream: tag `v0.21.3` → commit `feadad5e1e2bf638be6e2ca317d11657b09d4596`, tag object
    `aa2fd41232a0df39eb1197797e07ec81b89b9521` (GitHub API); archive SHA-256
    `5707c207…ad95e` re-confirmed by fresh download of `archive/refs/tags/v0.21.3.tar.gz`
    (6,742,314 bytes).
  - Action pins re-verified via `git ls-remote --tags`: checkout `3d3c42e5` = v7.0.1/v7;
    setup-java `b843ebf9` = v6.1.0; setup-gradle `3f5f9ada` = v6.4.0 (peeled);
    upload-artifact `cf430e03` = v7.0.2/v7; setup-android `be39fa83` = v4.0.4/v4.
- Work done: docs commit (PROJECT-STATUS.md, docs/sim/, ADR-0002 factual amendment —
  disclosed); corrected trio push (ci.yml, import-upstream.yml, import.sh) — this push
  starts the import by design; import run observed; post-push full-history audit.
- Outcome: see OPEN-ISSUES.md for the owner gates (merge approval; PR run approval).

## S-004 — 2026-12-01: CI trio corrected against the 11 owner requirements

- Scope: `.github/workflows/ci.yml`, `.github/workflows/import-upstream.yml`,
  `scripts/import/import.sh`. No architecture changes; nothing pushed that session.
- Result: corrected files + per-file diffs + VALIDATION-REPORT.md delivered locally
  (46/46 semantic assertions; `bash -n`; behavioral `rm_safe` test 7/7; all action pins
  verified; limitations documented — no actionlint/shellcheck in sandbox).
- Key fixes: workflow file included in its own push.paths (initial-commit trigger);
  push trigger made authoritative while the file is off the default branch; job guard
  `github.ref == 'refs/heads/develop'`; mktemp-created guarded workspace (`rm_safe`);
  rerun state machine (already_merged / no_change / pr_needed / pr_exists /
  stale_branch) with non-FF protection unchanged; GITHUB_TOKEN PR-run wording corrected;
  debug-APK artifact (megumi-debug-apk, 7d, if-no-files-found: error); release APK
  missing → error; setup-android v4.0.4 pinned by SHA in all Android-building jobs;
  job timeouts 45/40 min; matrix/tasks/permissions/caching/retention unchanged;
  provenance/license/telemetry/branding/no-force-push properties preserved.

## S-003 — 2026-12-01: import tooling v1 pushed; dry-run validated

- Commits: `df68e83` (docs amendments), `3018285` (import tooling + seed).
- Dry-run evidence (recorded in ADR-0002 "Validation"): provenance verified; 1,453 files
  extracted; exclusions enforced; patches clean; sanity green; wrapper jar intact;
  branch push simulated (1,436 changed files, 238,480 insertions); second run converged
  byte-identically and pushed nothing; third run with changed tooling refused by the
  non-FF guard. See F-001/F-002 for the two deliberate expected-failures.

## S-002 — 2026-11-29/30: ratified decisions + ADRs pushed

- Commits `d65a9c4`, `f509c7b` (GPL-3.0 adoption, owner decision), later ADRs.
- Decisions D1–D10 ratified with conditions; D8 amended to GPL-3.0.

## S-001 — 2026-11-29: Stage 0

- Full audit (repo + upstream v0.21.3 tree), architecture, license policy, roadmap,
  spec index, stage report pushed; repository made public (R3 closed; hosted runners
  free; macOS CI automatic — owner directive, no manual-only gating).
