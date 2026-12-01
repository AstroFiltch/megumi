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

**Stage 1 build consequence (superseded by ADR-0002):** the imported upstream workspace keeps its own module shape — KMP-ready Gradle build with convention plugins, android-target configuration (AUDIT.md §3.2) — because the CI-driven import delivers the real v0.21.3 tree (binaries and wrapper included), restoring D1's full letter. Megumi adds two seed modules of its own: `core/bridge` (the D3 localhost-bridge JSON contract, plain Kotlin/JVM so it compiles and tests on the macOS runners from day one) and `macos/MegumiBridgeKit` (SwiftPM mirror of that contract). The dedicated shared JVM core for macOS remains the Stage 12 spike (D3, R7); the upstream KMP shape is the baseline that spike will extend.

## 3. Module plan (imported v0.21.3 workspace + Megumi seeds)

Upstream modules land with the import (D1 baseline; spec-section ownership noted):

- **`:app`** — Compose application: UI shell, navigation, settings, reader consumers (§2 design system applies here and in `presentation-core`).
- **`:core:common`** — networking stack (OkHttp, DoH, interceptors incl. the sensitive-header redaction default, §18/§29), storage utils, security/privacy preferences.
- **`:core:archive` / `:core:metadata` / `:core:metro`** — archive reading (ZIP/RAR/7z/Epub), metadata parsing, DI wiring.
- **`:data`** — SQLDelight database (schema + migrations + `verifySqlDelightMigration` gate), repositories, backup serializers (§27).
- **`:domain`** — business models and interactors (the shared business logic).
- **`:source-api` / `:source-local`** — source/extension contract (Tachiyomi 1.4 API preserved, §18) and local-file sources (§19).
- **`:i18n` / `:icons:*` / `:presentation-core` / `:presentation-widget` / `:baseline-profile`** — strings, icon assets, shared presentation components, widget groundwork, startup baseline profiles.
- **`:telemetry`** — noop variant only (D6; the Firebase source variant is deleted by the import transform).

Megumi additions:

- **`core/bridge`** — macOS bridge contract v1 (kotlinx-serialization DTOs, plain JVM; tests run on all three CI runners).
- **`macos/MegumiBridgeKit`** — SwiftPM mirror of the bridge contract (build + test on both macOS runners).
- **`docs/`, `scripts/import/`, `licenses/`, `.github/workflows/`** — governance, import tooling, license retention, CI.

## 4. Security boundaries (§18, §29)

- Extension APKs = untrusted code (Stage 6). Inherits Mihon v0.21.x hardening: install/update only from the pinned origin repo, limited API surface, content classification enforced, sensitive-header redaction default-on. Megumi adds the §18 diagnostics lab — presented as diagnostics, never as a security guarantee.
- **§18 cross-origin rule:** upstream's networking stack (`:core:common`) ships sensitive-header redaction default-on; Megumi's own origin-guard interceptor (cookies, authorization and source-specific headers stripped on cross-origin redirects, MockWebServer-tested) lands with the Stage 6 extension hardening.
- macOS core: no dynamic extension loading by default; built-in providers only; per-provider network egress; App Sandbox + hardened runtime at packaging (Stage 12).
- Secrets/credentials: never committed (§31); tracker OAuth tokens in platform keystores (§23); logs redacted. Release signing keys are user-held.
- Backups: `.tachibk` import retained (§27); restore validates before touching the database (Stage 11).

## 5. Performance levers mapped to budgets (§5)

- Startup: baseline profile integration follows the upstream `app` import (Stage 2+).
- Memory: bounded image pipeline (coil3 + imagedecoder, wired when UI loads images), windowed webtoon prefetch/decode (Stage 5), LeakCanary in debug builds (Stage 2+).
- Data: SQLDelight + paging for large libraries (Stage 3+); migration test gates.
- **D2/D3 owner condition:** Intel macOS compatibility and memory use are requirements that must be **measured**, not assumed — measured first at the Stage 5/12 instrumentation points and recorded per §33.8. From Stage 1, the JVM core test suite runs on both macOS runners as the standing compile-and-run gate.

## 6. Decision log — ratified 2026-11-30

- **D1 — Import Mihon v0.21.3 lineage.** RATIFIED with owner condition: the pinned v0.21.3 foundation preserves `.tachibk` (§27) and Tachiyomi 1.4 extension (§18) compatibility. Tag commit `feadad5e1e2bf638be6e2ca317d11657b09d4596`. Import mechanics per §7 / ADR-0002 (CI-driven import).
- **D2 — macOS UI = SwiftUI/AppKit @ 13.0.** RATIFIED with owner condition: Intel compatibility and memory usage are measured requirements (§5 above).
- **D3 — macOS core = JVM service + localhost bridge.** RATIFIED with the same measurement condition. Stage 1 delivers the JSON bridge contract (`core/bridge` + `MegumiBridgeKit`).
- **D4 — Extensions Android-only; macOS = built-in + remote providers.** RATIFIED as proposed.
- **D5 — Data = SQLDelight 2.4.1 stack, pinned versions.** RATIFIED as proposed.
- **D6 — No telemetry.** RATIFIED as proposed.
- **D7 — GitHub Actions = build authority.** RATIFIED with owner amendment: the repository is public, so standard hosted runners are free; macOS jobs run **automatically** on pushes and PRs to `develop` (no manual-only gating), plus stage checkpoints and pre-release runs. Runners: `ubuntu-24.04`, `macos-15-intel`, `macos-15` only — no larger or paid runners. Concurrency cancellation on; artifact uploads and cache storage minimized.
- **D8 — License = GPL-3.0** (owner amendment of the Apache-2.0 proposal). Conditions: Apache-2.0 upstream code incorporated where GPLv3-compatible, preserving all notices and NOTICE obligations; attribution + dependency inventory maintained (`NOTICE.md`, `docs/THIRD-PARTY-NOTICES.md`, `docs/LICENSE-POLICY.md`); no license change without explicit owner approval.
- **D9 — Reuse the upstream image/reader stack; bounded webtoon work in Stage 5.** RATIFIED as proposed.
- **D10 — Test stack = junit-jupiter/kotest-assertions (+ mockk where needed); device + performance testing at the planned stages (Stage 5 onward).** RATIFIED with owner condition: progressive, evidence-backed.

## 7. Upstream import strategy (superseded by ADR-0002)

Earlier revisions of this section described a per-file "import ledger" forced by the sandbox's text-only API write channel. That constraint is lifted by the CI-driven import (ADR-0002): a standard-hosted-runner workflow downloads the pinned tag archive, records the resolved commit, tag object and archive SHA-256 in `docs/UPSTREAM.md`, copies the tree into the repository root with a small explicit exclusion list, retains the upstream Apache-2.0 text verbatim at `licenses/mihon-Apache-2.0.txt`, deletes the Firebase telemetry source variant (D6), applies the authored `branding.patch` and `detach-telemetry.patch`, sanity-checks the result, and pushes branch `import/mihon-v0.21.3` for CI verification and PR review. No force-push; the branch only fast-forwards; the transform is idempotent.

**Upstream reference:** `mihonapp/mihon` tag `v0.21.3`, commit `feadad5e1e2bf638be6e2ca317d11657b09d4596`, tag object `aa2fd41232a0df39eb1197797e07ec81b89b9521`, archive SHA-256 `5707c207e2cad5d867c6c0f4f3e33255c344f16453ffae6c9b616160504ad95e`.

- **Exclusions** (upstream paths replaced by Megumi governance): `README.md`, `LICENSE`, `.github/**`, `app/google-services.json` (dead Firebase template config once the plugins are detached), `CHANGELOG.md`, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, `.idea/`, `fastlane/` (upstream meta — Megumi governance lives in `docs/`; meta files remain retrievable from the pinned archive). Everything else lands — the whole foundation, including binaries and the Gradle wrapper. *(Amendment disclosed 2026-12-01: the exclusion list grew beyond the original three entries; rationale recorded here before the first import run.)*
- **Patches** (authored against the real tag tree, applied by the import): `branding.patch` (applicationId `app.megumi`, `app_name` Megumi, `rootProject.name` Megumi, `:core:bridge` include) and `detach-telemetry.patch` (`includeTelemetry` pinned false; Firebase plugin applications, Firebase catalog entries and the Crashlytics build-block removed).
- Telemetry evidence (D6): `telemetry/src/firebase/**` deleted; the noop variant compiles; the settings/onboarding telemetry UI self-hides via `telemetryIncluded`; no Firebase dependency or plugin remains in the build. Telemetry is pinned off twice: `include-telemetry=false` in `gradle.properties` and `includeTelemetry` hard-pinned `false` in build-logic `BuildConfig.kt` (no `-P` override can resurrect it).
- **Disclosed deviation (2026-12-01):** `detach-telemetry.patch` also corrects an upstream latent bug — `telemetry/build.gradle.kts` referenced `src/noop/AndroidManifext.xml` (typo); the file on disk is `AndroidManifest.xml`. Upstream's own CI never builds with telemetry detached, so the path was never exercised; Megumi's CI builds `assembleDebug` with telemetry detached, where the path must resolve.

## 8. Build system notes (Stage 1)

- Pins verified to exist on the live repositories during implementation: Gradle 9.8.2 (wrapper, committed by the import), AGP 9.4.1, Kotlin 2.4.21, Compose BOM-beta 2026.10.01, SQLDelight 2.4.1, OkHttp 5.5.1, coroutines 1.11.0, serialization 1.12.0, junit-jupiter 6.1.3, kotest-assertions 6.2.6, mockk 1.14.11.
- JDK: Kotlin toolchain 17 (upstream `mihon.versions.toml`); CI runs Gradle on temurin 21, mirroring upstream's own `.github/.java-version`.
- compileSdk 37.2 / minSdk 26 / targetSdk 36 — upstream tag values, spec §4 baseline preserved.
- `applicationId` is `app.megumi` (branding patch); source packages remain upstream's (`eu.kanade.tachiyomi.*` etc.) — extension ABI compatibility (§18) is preserved by keeping the FQCNs.
- The Gradle wrapper jar is committed by the import (binary transport is native to the CI path), so `./gradlew` works everywhere.
- macOS runners get the Android SDK via `android-actions/setup-android`, because the workspace configures Android modules even for JVM-only tasks.
