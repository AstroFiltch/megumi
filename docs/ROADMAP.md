# Megumi — Staged Implementation Roadmap (Stage 0, updated at the Stage 1 gate)

Rule set: sequential stages (§32); every stage ends with tests + builds + documentation + stage report and **stops for an explicit `CONTINUE`**. Stage 1 is authorized and in progress (owner ratification 2026-11-30).

## 1. Stage plan

| Stage | Goal | Key deliverables | Depends on |
| --- | --- | --- | --- |
| 0 — done | Audit & plan | docs/AUDIT.md, ARCHITECTURE.md, ROADMAP.md, SPEC-INDEX.md, stage report | — |
| 1 — in progress | Foundation | GPL-3.0 LICENSE + NOTICE + third-party inventory; Mihon v0.21.3 import per ledger (ARCHITECTURE §7); shared Kotlin/JVM core (`core/*`) with tests; `androidApp` Compose shell; `macos/MegumiBridgeKit` Swift package; CI: Android build/test/lint on `ubuntu-24.04`, core + Swift checks on `macos-15-intel` and `macos-15`, automatic on push/PR to `develop` | 0 |
| 2 | Core UI & navigation | Mihon `app`/`i18n` staged import (ledger batches); library/browse/history skeleton rebranded; design tokens (§2); navigation; empty/error/loading states; accessibility pass 1 | 1 |
| 3 | Local library & data | Upstream `data` schema comparison/merge (ledger); categories/collections, metadata editing, saved searches (§11/§13), history foundation (§24), DB migration framework + tests | 2 |
| 4 | Reader foundation | Paged + continuous reader on local source, zoom/pan, progress persistence, bookmarks, crash-safe checkpoints (§6) | 3 |
| 5 | Advanced reader & webtoon | Bounded webtoon pipeline (§7), adaptive image loading (§8), reader presets, Macrobenchmark budget runs (§5), CI emulator instrumented tests | 4 |
| 6 | Sources & extensions | Upstream network package + `HttpSource` import (ledger); extension repo manager, v0.21.3-API loading, browse/search, §18 security hardening + diagnostics lab, per-source rules | 2 |
| 7 | Downloads & offline | Queue, scheduler, storage manager (§20), release calendar, per-category rules | 3, 6 |
| 8 | Advanced library & discovery | Visual query builder, dynamic categories, smart collections (§11), discovery/home (§12), recommendations, edition reconciliation (§14) | 3 |
| 9 | Integrity & migration | Collection integrity scanner (§16), migration assistant with rollback (§17) | 3, 6, 7 |
| 10 | OCR & language tools | On-device OCR (§9), searchable pages, dictionary/flashcard exports, panel-by-panel mode (§10) | 4, 7 |
| 11 | Backups & interop | `.tachibk` + Megumi backup format (§27), selective restore, progress-conflict UI (§28), remote libraries (§22: Komga/Kavita/OPDS/WebDAV/Suwayomi), local network (§21) | 3, 6 |
| 12 | macOS completion | SwiftUI app (§4 native UX), bridge runtime, **measured** Intel + Apple Silicon verification (macos-15-intel / macos-15 builds + owner-side Intel 13.7.8 smoke test), packaging/notarization pipeline, JS-on-JVM spike | 2–8, 11 |
| 13 | Widgets & polish | Glance widgets + quick actions (§26), trackers (§23), statistics (§24), display profiles (§25), localization (i18n), final accessibility pass | 2–8 |
| 14 | Release prep | Full regression + security/performance audits (§30), release artifacts & signing (user-held keys), docs freeze, §35 definition-of-done checklist | all |

Stages are strictly sequential per §32; "depends on" lists in-order prerequisites only.

## 2. Performance budgets (§5 — BUDGETS, NOT MEASUREMENTS)

Until instrumented (Stage 5: Macrobenchmark + CI emulator), every number below is a target/estimate. No stage report may present them as measurements (§33.8).

| Metric | Budget (mid-range device) | Budget (Android Go / 2 GB) | Notes |
| --- | --- | --- | --- |
| Cold start | ≤2.0 s p50, ≤3.5 s p95 | ≤3.5 s p50 | with baseline profile active |
| Warm start | ≤0.8 s p50 | ≤1.2 s p50 | |
| Idle memory (30 s on library) | ≤180 MB | ≤120 MB | no downloads active |
| Library scroll (10k entries) | 60 fps, no visible jank | 45 fps floor | paging + coil3 |
| Reader page advance (cached) | ≤100 ms p95 | ≤150 ms p95 | gesture → bitmap presented |
| Reader first paint (network, 10 Mbps) | ≤400 ms p95 | ≤600 ms p95 | placeholder ≤50 ms |
| Webtoon pipeline peak | ≤350 MB heap on a 2 GB device | same | windowed prefetch/decode; 8000 px+ pages without OOM |
| Library DB query p95 | ≤50 ms @ 5k entries | ≤80 ms | indexed; migration ≤10 s @ 5k |
| Release APK (arm64) | ≤35 MB | ≤35 MB | upstream v0.21.3 arm64 ≈27.8 MB baseline |
| Battery | no polling; WorkManager Wi-Fi/charging constraints | same | §5 |

macOS budgets (Stage 12 — **owner condition: measured, not assumed**): cold launch ≤2.5 s on 2018-class Intel MacBook; idle RSS ≤400 MB including the JVM core (verify with the chosen embedded JRE); memory ceilings for 1 GB+ chapter archives to be fixed in Stage 12.

## 3. Risk register

| ID | Risk | Severity | Mitigation | Residual |
| --- | --- | --- | --- | --- |
| R1 | macOS Intel: K/N `macosX64` tier-3 + deprecated (Kotlin 2.3+) | High | D2/D3: SwiftUI UI + JVM core — no K/N on the required Intel target | JVM overhead on Intel **measured** in Stage 12 (owner condition) |
| R2 | Sandbox cannot build Android/macOS (no SDK/Xcode; 2 cores/4 GB) | High | CI is the build authority; local work = code review + JVM-only core builds (JDK 17 + Gradle installed locally in Stage 1) | None beyond CI dependency |
| R3 | macOS CI cost | Closed | Superseded 2026-11-30: repository went **public**; standard hosted runners are free; owner directive removes any manual-only gating of macOS CI | — |
| R4 | Upstream drops `.tachibk` + 1.4 extensions after v0.21.3 | Medium | Import pinned at the v0.21.3 lineage; Megumi owns backup-format support (Stage 11 tests); per-cherry-pick review (§3) | Growing divergence from upstream main |
| R5 | Extension security (classloader ≠ sandbox; §18) | High | Inherit v0.21.x hardening (pinned repos, limited access, content classification, header redaction); diagnostics lab; no arbitrary sideload | Zero-risk impossible; honest diagnostics only |
| R6 | Intel 13.7.8 runtime verification (no macos-13 runner) | Medium | Build on macos-15-intel with deployment target 13.0; Xcode deployment support verified in Stage 12; owner smoke test on real Intel 13.7.8 before release | Requires an owner-side device test |
| R7 | KMP `jvm()` enablement effort in upstream `data`/`domain` | Medium | Stage 1 core is plain Kotlin/JVM (ARCHITECTURE §2); upstream data import compared at Stage 3; interface-first seams | Stage 12 scope creep |
| R8 | Toolchain churn (AGP 9.4.1 / Kotlin 2.4.21 / Gradle 9.8.2 are very fresh) | Medium | Version-catalog pins from the v0.21.3 tag; deliberate upgrade cadence (§34) | Security patches may force upgrades |
| R9 | Secrets/signing hygiene (§31) | Medium | History scanned clean 2026-11-30 (all blobs, both branches); no keystores/tokens in the repo; CI = debug signing only; release keys user-held | Ongoing vigilance on every push |
| R10 | Per-file API import channel (no git credentials in sandbox) | Medium | Import ledger (ARCHITECTURE §7) tracks verbatim/adapted/deferred items; staged batches per stage; owner may push the rebranded tree directly if credentials are supplied | Full-tree import completes only via staged batches or owner-side push |

## 4. Stage 1 preconditions — CHECKED 2026-11-30

1. Owner `CONTINUE` — **received** with Stage 1 authorization.
2. Ratification of D1–D10 — **received**: D1–D7 and D9–D10 approved with conditions; D8 amended to GPL-3.0 (ARCHITECTURE §6).
3. Import mechanics — **resolved**: ratified D1 pin + documented ledger strategy (ARCHITECTURE §7).
4. CI budget — **superseded**: public repository, free standard runners; owner directive requires automatic macOS CI (no manual-only gating).
