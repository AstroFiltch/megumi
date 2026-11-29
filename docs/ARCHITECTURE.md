# Megumi — Architecture Plan (Stage 0, ratified at the Stage 1 gate)

Status: **D1–D7 and D9–D10 ratified by the owner on 2026-11-30** with conditions recorded in §6; **D8 amended by the owner to GPL-3.0**. This document records the ratified state and the Stage 1 build decisions taken under it.
Scope: satisfies spec §4 (cross-platform architecture + explicit KMP/CMP evaluation), §5 (performance engineering), §18/§29 (security).

## 1. Decision summary (ratified state)

| Area | Decision | Spec anchor |
| --- | --- | --- |
| Android foundation | Import Mihon **v0.21.3** lineage, rebrand to Megumi, strip telemetry (ratified) | §4 "Mihon as the primary Android foundation" |
| Shared core | Kotlin/JVM modules shared by Android and macOS; `jvm()`/KMP shape revisited at the Stage 12 spike | §4 shared business logic |
| macOS UI | SwiftUI/AppKit, deployment target macOS 13.0 (ratified; Intel compat + memory must be **measured**, not assumed) | §4 native-UX fallback clause |
| macOS core | JVM (Kotlin) core embedded in the app, localhost JSON bridge (ratified) | §4; Suwayomi precedent |
| Extensions | Android: Mihon APK extension system (v0.21.3 API). macOS: built-in + remote providers only (ratified) | §18/§19/§22 |
| Data | SQLDelight 2.4.1 (ratified, pinned) | upstream continuity |
| Telemetry | None (ratified) | §29 |
| Builds | GitHub Actions, standard hosted runners, public repo: `ubuntu-24.04`, `macos-15-intel`, `macos-15`; automatic on push/PR to `develop` (owner amendment of D7) | §31 |
| License | **GPL-3.0** (owner decision, amending the Stage 0 Apache-2.0 proposal); Apache-2.0 upstream incorporated per `docs/LICENSE-POLICY.md` | §31 license audit/attribution |
| Toolchain baseline | minSdk 26 / targetSdk 36 / Java 17 / Kotlin 2.4.21 / AGP 9.4.1 / Gradle 9.8.2 (pinned from upstream tag v0.21.3) | §4 baseline preservation |

## 2. KMP / CMP evaluation (spec §4 mandate — ratified)

Findings (evidence in docs/AUDIT.md §3–§5):

1. Mihon main is **KMP-shaped** (KMP + AGP KMP-library plugins, moko-resources, SQLDelight androidx-driver, coil3) but configures only an Android target; `data`/`domain` carry Android couplings (e.g., WorkManager).
2. Kotlin/Native `macosX64` — the only K/N route to Intel macOS — is tier 3 and deprecated as of Kotlin 2.3. An Intel-macOS Megumi path built on K/N would rest on a deprecated backend while Mihon tracks Kotlin 2.4.21.
3. Compose Multiplatform desktop on macOS runs on the JVM (works on Intel), but it does not deliver the "genuinely excellent native-feeling macOS experience" (menus, toolbars, window management, system integration) demanded by §4, and it forces the skiko + Compose runtime into the app.
4. The JVM on macOS supports everything the core needs (OkHttp, SQLDelight JDBC driver, QuickJS JVM binding); Suwayomi-Server (MPL-2.0, reference-only) proves a JVM process can run the Mihon source/extension stack headless.

**Decision (D2/D3, ratified): share the core, not the UI.** Android keeps Compose (Mihon UI); macOS gets a SwiftUI/AppKit UI over a JVM core service embedded in the app, bridged over localhost (JSON contract in `core/bridge`, mirrored by `macos/MegumiBridgeKit` in Swift). This follows spec §4's explicit fallback clause.

Alternatives rejected (ratified): full-CMP shared UI (native-UX bar + runtime weight on Android Go), K/N macosArm64-only (abandons Intel), pure-Swift duplicate logic (highest maintenance cost).

**Stage 1 build consequence:** the shared core modules are plain Kotlin/JVM libraries (`org.jetbrains.kotlin.jvm`), not upstream's KMP-with-Android-target shape. Rationale: D3 makes the JVM the shared runtime on both platforms; plain JVM modules remove the KMP/AGP-library plugin complexity from the critical path while delivering identical shared logic today. The upstream KMP shape is reintroduced only if the Stage 12 spike shows a concrete need (R7) — this is a build-shape decision, not an architecture change.

## 3. Module plan

- **`core/common`** — logging facade, `AppError` hierarchy, shared constants (includes the `mihon.core.common.extensions` shim used by imported upstream files).
- **`core/model`** — Megumi domain models (Manga, Chapter, Category, ReadingHistory) + pure logic.
- **`core/bridge`** — kotlinx-serialization DTOs defining the localhost macOS bridge contract (v1), mirrored 1:1 by `macos/MegumiBridgeKit` in Swift.
- **`core/database`** — SQLDelight v1 schema (manga, chapters, categories, manga-category, history) + migration-test harness.
- **`core/network`** — OkHttp client factory + the §18 cross-origin credential-redaction interceptor.
- **`core/source-api`** — verbatim-imported upstream source interfaces/models (see §7) + Megumi test fixtures.
- **`androidApp`** — minimal Compose application shell (theme, single Library screen with an honest empty state, build-info diagnostics). Real navigation/UI begins in Stage 2.
- **`macos/MegumiBridgeKit`** — SwiftPM package: bridge DTO mirrors + JSON codec tests (compiled and tested on both macOS runners from Stage 1).

Deferred by design (ledger in §7): upstream `app` UI modules, `data` schema (Stage 3 comparison), network package + `HttpSource`/`ParsedHttpSource`/`ConfigurableSource` (Stage 6), telemetry module (never imported, per D6).

## 4. Security boundaries (§18, §29)

- Extension APKs = untrusted code (Stage 6). Inherits Mihon v0.21.x hardening: install/update only from the pinned origin repo, limited API surface, content classification enforced, sensitive-header redaction default-on. Megumi adds the §18 diagnostics lab — presented as diagnostics, never as a security guarantee.
- **`core/network` implements §18's cross-origin rule from Stage 1:** cookies, authorization and source-specific request headers are stripped when a redirect crosses to an unrelated origin (unit-tested with MockWebServer).
- macOS core: no dynamic extension loading by default; built-in providers only; per-provider network egress; App Sandbox + hardened runtime at packaging (Stage 12).
- Secrets/credentials: never committed (§31); tracker OAuth tokens in platform keystores (§23); logs redacted. Release signing keys are user-held.
- Backups: `.tachibk` import retained (§27); restore validates before touching the database (Stage 11).

## 5. Performance levers mapped to budgets (§5)

- Startup: baseline profile integration follows the upstream `app` import (Stage 2+).
- Memory: bounded image pipeline (coil3 + imagedecoder, wired when UI loads images), windowed webtoon prefetch/decode (Stage 5), LeakCanary in debug builds (Stage 2+).
- Data: SQLDelight + paging for large libraries (Stage 3+); migration test gates.
- **D2/D3 owner condition:** Intel macOS compatibility and memory use are requirements that must be **measured**, not assumed — measured first at the Stage 5/12 instrumentation points and recorded per §33.8. From Stage 1, the JVM core test suite runs on both macOS runners as the standing compile-and-run gate.

## 6. Decision log — ratified 2026-11-30

- **D1 — Import Mihon v0.21.3 lineage.** RATIFIED with owner condition: the pinned v0.21.3 foundation preserves `.tachibk` (§27) and Tachiyomi 1.4 extension (§18) compatibility. Tag commit `feadad5e1e2bf638be6e2ca317d11657b09d4596`. Import mechanics per §7 ledger.
- **D2 — macOS UI = SwiftUI/AppKit @ 13.0.** RATIFIED with owner condition: Intel compatibility and memory usage are measured requirements (§5 above).
- **D3 — macOS core = JVM service + localhost bridge.** RATIFIED with the same measurement condition. Stage 1 delivers the JSON bridge contract (`core/bridge` + `MegumiBridgeKit`).
- **D4 — Extensions Android-only; macOS = built-in + remote providers.** RATIFIED as proposed.
- **D5 — Data = SQLDelight 2.4.1 stack, pinned versions.** RATIFIED as proposed.
- **D6 — No telemetry.** RATIFIED as proposed.
- **D7 — GitHub Actions = build authority.** RATIFIED with owner amendment: the repository is public, so standard hosted runners are free; macOS jobs run **automatically** on pushes and PRs to `develop` (no manual-only gating), plus stage checkpoints and pre-release runs. Runners: `ubuntu-24.04`, `macos-15-intel`, `macos-15` only — no larger or paid runners. Concurrency cancellation on; artifact uploads and cache storage minimized.
- **D8 — License = GPL-3.0** (owner amendment of the Apache-2.0 proposal). Conditions: Apache-2.0 upstream code incorporated where GPLv3-compatible, preserving all notices and NOTICE obligations; attribution + dependency inventory maintained (`NOTICE.md`, `docs/THIRD-PARTY-NOTICES.md`, `docs/LICENSE-POLICY.md`); no license change without explicit owner approval.
- **D9 — Reuse the upstream image/reader stack; bounded webtoon work in Stage 5.** RATIFIED as proposed.
- **D10 — Test stack = junit-jupiter/kotest-assertions (+ mockk where needed); device + performance testing at the planned stages (Stage 5 onward).** RATIFIED with owner condition: progressive, evidence-backed.

## 7. Upstream import strategy and ledger

Constraint discovered at implementation: the sandbox has no git write credentials, so **all repository writes go through the authorized GitHub API channel, which accepts text files one commit at a time**. The v0.21.3 tree contains **1,453 files** (723 in `app`, 141 icon assets, 138 i18n files) — a single-pass full import is not feasible through this channel and binary assets cannot pass through it at all. Strategy: import what Stage 1 needs verbatim, keep a public ledger, and complete the remaining import through staged batches in later stages (or a one-time owner-side `git push` of the rebranded tree if the owner prefers to supply credentials — decision open to the owner).

**Upstream reference:** `mihonapp/mihon` tag `v0.21.3`, commit `feadad5e1e2bf638be6e2ca317d11657b09d4596`, Gradle 9.8.2, AGP 9.4.1, Kotlin 2.4.21, catalog `gradle/libs.versions.toml` (provenance recorded per file in its provenance header).

### 7.1 Imported verbatim (this stage)

`source-api` model/interface set — 13 files listed in `NOTICE.md` (packages preserved: `eu.kanade.tachiyomi.source.*` — required for future extension-API compatibility, §18). Provenance headers added; no content removed.

### 7.2 Adapted (deviations documented in file headers)

- `model/FilterList.kt` — Compose `@Stable` annotation removed (JVM core has no Compose runtime).
- `model/Page.kt` — `android.net.Uri` → `java.net.URI`.
- `core/common` — new `mihon.core.common.extensions.Constants.kt` shim providing `EMPTY`, referenced by the upstream `SMangaImpl`/`SChapterImpl`.

### 7.3 Deferred (tracked for later stages)

| Item | Upstream size | Planned stage | Reason |
| --- | --- | --- | --- |
| `app` module (UI, DI, everything user-facing) | 723 files | Stage 2+ staged batches | too large for one pass; UI work starts Stage 2 |
| `i18n` (moko-resources strings) | 138 files | Stage 2 | pairs with the first UI screens |
| `icons` assets | 141 files | Stage 2/13 | binary assets — cannot pass the text-only channel; app ships without launcher icon assets in Stage 1 |
| `data` SQLDelight schema (12 `.sq` files) + repositories | 60 files | Stage 3 | Megumi v1 schema authored fresh in Stage 1; upstream schema compared/merged at Stage 3 before any user data exists |
| `eu.kanade.tachiyomi.network` + `HttpSource`/`ParsedHttpSource`/`ConfigurableSource` | part of `core/common`+`source-api` | Stage 6 | extension loading lands with the extension system; Megumi's own client factory covers Stage 1 needs |
| `presentation-core` / `presentation-widget` | 100 files | Stage 2/13 | widget work is Stage 13 |
| build-logic convention plugins | 22 files | n/a | replaced by direct per-module build files with the same pins; revisit only if module count justifies it |
| `telemetry` | 6 files | never (D6) | stripped |
| Gradle wrapper binaries | 2 files | when a git-credential path exists | binary; CI pins Gradle 9.8.2 via `gradle/actions/setup-gradle` instead |

## 8. Build system notes (Stage 1)

- Gradle 9.8.2 (upstream wrapper pin), AGP 9.4.1 (upstream tag pin — `main@HEAD` values are not used), Kotlin 2.4.21, Java toolchain 17.
- **compileSdk 36 in Stage 1** (upstream tags 37.2, an AGP 9 minor-SDK value): Stage 1 uses only stable AndroidX APIs; the upstream value is adopted when its APIs are first needed. Deviation is recorded here rather than silently inherited.
- `androidApp` `applicationId` is `app.megumi`; upstream packages (`eu.kanade.tachiyomi.*`) are preserved inside imported source files for compatibility.
- No Gradle wrapper in-repo (see ledger); CI installs Gradle 9.8.2 via `gradle/actions/setup-gradle` with a pinned version.
- Repositories: `google()`, `mavenCentral()`, `gradlePluginPortal()` — no JitPack dependency in Stage 1.
