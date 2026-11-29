# Megumi — Architecture Plan (Stage 0)

Status: proposed by engineering, pending owner ratification at the Stage 0 gate (§33.13).
Scope: satisfies spec §4 (cross-platform architecture + explicit KMP/CMP evaluation), §5 (performance engineering), §18/§29 (security).

## 1. Decision summary

| Area | Decision | Spec anchor |
| --- | --- | --- |
| Android foundation | Import Mihon **v0.21.3** lineage, rebrand to Megumi, strip telemetry | §4 "Mihon as the primary Android foundation" |
| Shared core | Keep upstream's KMP-shaped modules (`domain`, `data`, `source-api`, `core-metadata`); add `jvm()` target incrementally | §4 KMP evaluation |
| macOS UI | SwiftUI/AppKit, deployment target macOS 13.0 | §4 native-UX fallback clause |
| macOS core | JVM (Kotlin) core service embedded in the app, localhost JSON/WebSocket bridge | §4; Suwayomi precedent |
| Extensions | Android: Mihon APK extension system (v0.21.3 API). macOS: built-in providers only (local, Komga, Kavita, OPDS, WebDAV/Suwayomi client) | §18/§19 |
| Data | SQLDelight 2.4.1 (+ androidx driver, paging3 extensions) | upstream continuity |
| Telemetry | None (FOSS lineage) | §29 |
| Builds | GitHub Actions: Android on ubuntu-24.04; macOS Intel on `macos-15-intel`; Apple Silicon on `macos-15` | user decision + §31 |
| Toolchain baseline | minSdk 26 / targetSdk 36 / Java 17 / Kotlin 2.4.21 / AGP 9.5.3 (pinned) | §4 baseline preservation |

## 2. KMP / CMP evaluation (spec §4 mandate)

Findings (evidence in docs/AUDIT.md §3–§5):

1. Mihon main is **already KMP-shaped** (KMP + AGP KMP-library plugins, moko-resources, SQLDelight androidx-driver, coil3) but configures only an Android target; `data`/`domain` carry Android couplings (e.g., WorkManager).
2. Kotlin/Native `macosX64` — the only K/N route to Intel macOS — is tier 3 and deprecated as of Kotlin 2.3. An Intel-macOS Megumi path built on K/N would rest on a deprecated backend while Mihon tracks Kotlin 2.4.21.
3. Compose Multiplatform desktop on macOS runs on the JVM (works on Intel), but it does not deliver the "genuinely excellent native-feeling macOS experience" (menus, toolbars, window management, system integration) demanded by §4, and it forces the skiko + Compose runtime into the app.
4. The JVM on macOS supports everything the core needs (OkHttp, SQLDelight JVM driver, QuickJS JVM binding); Suwayomi-Server (MPL-2.0, reference-only) proves a JVM process can run the Mihon source/extension stack headless.

**Decision (D2/D3): share the core, not the UI.** Android keeps Compose (Mihon UI); macOS gets a SwiftUI/AppKit UI over a JVM core service embedded in the app, bridged over localhost (JSON + WebSocket, kotlinx-serialization DTOs). This follows spec §4's explicit fallback clause: "If Compose Multiplatform cannot meet the Intel compatibility or native UX requirements, use SwiftUI/AppKit for the desktop UI. Do not force shared UI where native UI produces a better result."

Alternatives rejected:
- Full-CMP shared UI — fails the native-UX bar; adds runtime weight on Android Go targets.
- K/N macosArm64-only macOS — abandons the required Intel target.
- Pure-Swift macOS with no shared core — duplicates all business logic (library, integrity, migration, OCR pipelines); highest long-term maintenance cost.

## 3. Module plan (dependency-aware)

- **Stage 1 (foundation):** import the Mihon `v0.21.3` snapshot in-tree; rebrand namespace/applicationId to Megumi; strip `telemetry`/Firebase; pin the Gradle workspace; add CI; keep an `upstream` remote for cherry-picks (§31/§34).
- **Stages 2–5:** UI + reader work in `app` (Compose) against upstream `domain`/`data` as-is; Megumi-specific modules added only where the spec demands new capability.
- **Stage 6+:** extension system work; Android keeps APK extensions; macOS built-in providers implemented as KMP modules from the start (reusable by both platforms later).
- **Stage 12 (macOS):** enable `jvm()` targets on `core`/`core-metadata`/`source-api` (+ pragmatic parts of `domain`/`data`); implement the Swift bridge client; spike: QuickJS JVM binding for JS sources (default off).

Rule (§34): no architectural change without a demonstrated reason; every cherry-pick is reviewed individually (origin, implementation, dependencies, cost, benefit, license).

## 4. Security boundaries (§18, §29)

- Extension APKs = untrusted code. Inherits Mihon v0.21.x hardening: install/update only from the pinned origin repo, limited API surface, content classification (Safe/Mixed/18+) enforced, sensitive-header redaction default-on. Megumi adds the §18 diagnostics lab (metadata, permission/API use, dependencies, signature checks) — presented as diagnostics, never as a security guarantee.
- macOS core: no dynamic extension loading by default; built-in providers only; per-provider network egress; App Sandbox + hardened runtime at packaging.
- Secrets/credentials: never committed (§31); tracker OAuth tokens in platform keystores (§23); logs redacted.
- Backups: `.tachibk` import retained (§27); restore validates before touching the database; progress-conflict resolution is interactive (§28).

## 5. Performance levers mapped to budgets (§5)

- Startup: upstream `baseline-profile` module + profileinstaller — budget in ROADMAP §2.
- Memory: bounded image pipeline (coil3 + imagedecoder), windowed webtoon prefetch/decode (Stage 5), LeakCanary in debug builds.
- Data: SQLDelight + paging3 for large libraries; migration test gates.
- Widgets: Glance (upstream) — Stage 13.

Full budget table: docs/ROADMAP.md §2 — all values are budgets/estimates until measured per §33.8.

## 6. Decision log

- **D1 — Import Mihon v0.21.3 lineage (not main@HEAD).** Last upstream version with `.tachibk` + 1.4-extension compatibility (§27); 0.21.x hardening inherited. Alternatives: main@HEAD loses compat; greenfield violates §4.
- **D2 — macOS UI = SwiftUI/AppKit @ deployment target 13.0.** Alternatives: CMP desktop (native-UX/weight), K/N (deprecated Intel).
- **D3 — macOS core = JVM service + localhost bridge; shared core via `jvm()` targets.** Alternatives: pure Swift (logic duplication), K/N (tier-3 Intel).
- **D4 — Extensions Android-only; macOS = built-in providers; JS-on-JVM spike in Stage 12, default off.**
- **D5 — Data = SQLDelight 2.4.1 stack.** Migration changes gated by tests.
- **D6 — No telemetry: FOSS lineage; crash reporting off by default (§29); local diagnostics only.**
- **D7 — GitHub Actions = build authority; macOS jobs gated for cost (R3); artifacts attached per stage.**
- **D8 — Apache-2.0 license + NOTICE attribution (Mihon and Apache-2.0 forks); MPL-2.0 projects are reference-only.**
- **D9 — Reuse the upstream image/reader stack (imagedecoder, coil3); bounded webtoon engine work in Stage 5 (§7/§8).**
- **D10 — Test stack = upstream lineage (junit-jupiter, kotest-assertions, mockk); instrumented tests + Macrobenchmark from Stage 5.**
