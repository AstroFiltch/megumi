# Megumi — Stage 0 Audit (Environment & Upstream)

Stage: 0 · Date: 2026-11-30 (Asia/Shanghai) · Auditor: engineering agent per spec §32 Stage 0

Every claim below is tied to evidence collected on 2026-11-29/30. Raw probe output: `scripts/env_probe.sh` (local); upstream sources linked in §7.

## 1. Repository state (AstroFiltch/megumi)

| Item | Evidence |
| --- | --- |
| Visibility | Private at audit time; **changed to public by the owner on 2026-11-30** (see ROADMAP R3/R10 and ADR-0002) |
| Created | 2026-11-29T13:16:27Z |
| Description | "a mihon based manga/manhwa/comic and other similar reader" |
| Initial state | Completely empty — no branches, no commits (API: "Git Repository is empty" on `refs/heads/main`) |
| Bootstrap | `main` initialized with a placeholder README reserving it for release snapshots (commit `b6bf361`); `develop` created from it for all development (user-authorized) |
| Issues / PRs | 0 / 0 |

- Existing source code: none. Existing documentation: none (created this stage). Existing tests: none.
- Existing working features: none. Incomplete/broken features: none. Megumi is greenfield — there is no pre-existing application, so per §32 Stage 0 the audit concentrates on the development environment and the upstream ecosystem.
- Local workspace `/home/z/my-project`: fresh git repo, `main` @ `878e358` ("Initial commit"), no remotes; untracked `scripts/` (probe tooling) and `upload/` (spec source).
- No GitHub write access from the shell (no `gh` CLI, no credential helper, no token env): all repository writes go through the authorized GitHub tool channel.

## 2. Development environment (probe: `scripts/env_probe.sh`)

| Dimension | Result | Impact |
| --- | --- | --- |
| OS / arch | Debian GNU/Linux 13 (trixie), x86_64, kernel 5.10.134 | Linux-only sandbox |
| CPU / RAM / disk | 2 cores, 4.1 GiB RAM, 8.0 GiB free disk | Tight for full Android builds; CI is the build authority |
| JDK | OpenJDK 21.0.13 — JRE only, `javac` missing | Local Gradle/Kotlin builds not viable |
| Android SDK | `ANDROID_HOME`/`ANDROID_SDK_ROOT` unset; `adb`, `sdkmanager`, `aapt2`, `apkanalyzer` all missing | No local Android build/emulator capability |
| Xcode / Swift | `xcodebuild`, `swift` missing | No local macOS capability (impossible on Linux) |
| Gradle / Maven | not installed | CI / Gradle wrapper owns builds |
| Other tooling | git 2.47.3, node 24.22.3, python 3.12.16, zip/unzip/curl/wget present | Enough for scripting, docs and QA |
| Network egress | dl.google.com 200, services.gradle.org 200, repo1.maven.org 200, maven.google.com 301 (reachable), api.github.com 200 | Dependency resolution would work locally if ever needed |

**Conclusion:** this sandbox can author, review and (later) run JVM-only tests, but it cannot produce Android APKs or macOS artifacts. All builds are delegated to GitHub Actions (user-confirmed decision).

## 3. Upstream foundation: Mihon (verified 2026-11-30, tree `5d50c8e`)

### 3.1 Toolchain (`gradle/mihon.versions.toml` @ `cbb7a90`)
- Android: minSdk **26** (Android 8.0), targetSdk 36, compileSdk 37.2, NDK 29.0.14206865, Java 17.
- Kotlin 2.4.21, Android Gradle Plugin 9.5.3 (`gradle/libs.versions.toml` @ `e8d716e`).
- Spec §4 requires preserving the established Android API baseline → **minSdk 26 is Megumi's baseline**.

### 3.2 Module structure (repo root listing)
`app`, `baseline-profile`, `core`, `core-metadata`, `data`, `domain`, `i18n`, `icons`, `presentation-core`, `presentation-widget`, `source-api`, `source-local`, `telemetry`.
Base build logic (`gradle/build-logic/.../PluginKotlinMultiplatform.kt` @ `e8af937`) applies `kotlin-multiplatform` + AGP's `com.android.kotlin.multiplatform.library` and configures **only an Android target**: main is KMP-ready in shape (moko-resources, SQLDelight androidx-driver, coil3) but still Android-only in effect.

### 3.3 Key dependencies (`gradle/libs.versions.toml` @ `e8d716e`)
- UI: Compose BOM 2026.11.01, Material 3 adaptive, navigation3 1.2.2, Glance 1.2.0 (widgets).
- Data: SQLDelight 2.4.1 (+ androidx-driver 0.2.2, paging3 extensions, coroutines/async), androidx-paging 3.5.3, work 2.12.0, preference 1.2.1.
- Network: OkHttp 5.5.1 (brotli/zstd/DoH), jsoup 1.24.1, coil 3.6.3 (network-okhttp).
- Sources: QuickJS binding (`com.github.zhanghai.quickjs-java:quickjs-android`, commit-pinned), libarchive (`me.zhanghai.android.libarchive` 1.1.7 — ZIP/RAR/7z etc.), imagedecoder (`ca.mpreg:imagedecoder` 18), unifile.
- Trackers: Apollo 5.2.0 (GraphQL). DI: metro 1.6.0 (+ injekt 1.16.1 legacy). i18n: moko-resources 0.26.4.
- Telemetry (to strip): firebase-bom 35.2.0, firebase-crashlytics, google-services 4.6.0. A FOSS flavor exists (release asset `mihon-v0.21.3-foss.apk`).
- Quality: aboutLibraries 15.3.0, leakCanary 2.14, benchmark 1.5.0 + baselineProfile 1.5.0, uiautomator 2.4.1; tests: junit-jupiter 6.1.3, kotest-assertions 6.2.7, mockk 1.14.12; lint: spotless 8.12.0, ktlint 1.8.0.

### 3.4 Latest release: v0.21.3 (published 2026-10-25)
- **Announced end of compatibility**: v0.21.3 is the last major version supporting Tachiyomi's `.tachibk` backup format and extensions made for it; the next version drops both.
- Extension hardening (v0.21.0+): install/update only from the origin repo; content preferences replace the NSFW toggle (Safe/Mixed/18+); "limited what extensions can access from the app".
- Privacy (v0.21.3): "Redact sensitive headers" setting, on by default.
- Performance: big-library speedups (library/history/updates/browse/statistics/details), reader preloading, faster download queueing, backup create/restore with much less memory.
- Trackers: Comick added; MangaBaka listed first; `id:` search across trackers.
- Release APK sizes (decimal MB): arm64-v8a ≈27.8, armeabi-v7a ≈24.6, x86_64 ≈30.3, universal ≈68.2, FOSS ≈67.3.

**Implications:** (1) pin Megumi's import at the **v0.21.3 lineage** — `main@HEAD` would lose `.tachibk` and 1.4-extension compatibility that spec §27 requires; (2) the 0.21.x hardening directly serves spec §18/§29 and is inherited rather than rebuilt.

### 3.5 License
Mihon `LICENSE` file present (10.1 KB, size consistent with Apache-2.0 text); mihon.app/forks describes Mihon as "Open-source Apache Licensed". Full-text verification happens at the Stage 1 import before any code is committed (spec §31).

## 4. Forks & ecosystem (verified via project READMEs, 2026-11-30)

| Project | What it is | License (verified) | Notes for Megumi |
| --- | --- | --- | --- |
| Komikku | Fork of TachiyomiSY & Mihon ("always up-to-date with Mihon & SY") | Apache-2.0 | Feature pool: source-site suggestions, hidden categories, per-entry theme color, bulk-favorite, entry merging, feed backup, 2-way tracker sync; Android 8.0+ |
| TachiyomiSY | Fork of TachiyomiAZ tracking Mihon | LICENSE file present; type not verified | Feature pool: Latest tab (up to 5 sources), auto webtoon detection, recommendations (MAL/AniList/similar-manga), lewd filter, tracking filter/search, dynamic categories, manga info editing |
| Yomihon | Community fork of Mihon | Apache-2.0 | Feature pool: built-in OCR text recognition, Yomitan dictionary support, one-click Anki cards, experimental offline panel-by-panel reading |
| TachiyomiJ2K / TachiyomiAZ / Yōkai | Listed on mihon.app/forks | not verified | Design-lineage references (J2K redesign; AZ classic; Yōkai = best of J2K) |
| Suwayomi-Server | **Not a fork** — independent Mihon-compatible server that runs Mihon extensions | **MPL-2.0** | JVM (Java 21+) + AndroidCompat layer proves the source/extension stack runs headless on a JVM; HTTP client/server split is the precedent for Megumi's macOS core bridge |

License rule for integration (spec §3): Apache-2.0 forks are code-eligible with attribution; MPL-2.0 (Suwayomi) is reference-only — no code copying, protocol/behavioral inspiration only.

## 5. Platform compatibility risks (register with mitigations: docs/ROADMAP.md §3)

- **Intel macOS**: Kotlin/Native `macosX64` is support-tier 3 and deprecated starting Kotlin 2.3 (kotlinlang "What's new in Kotlin 2.3.0"; YouTrack KT-78660) — an Intel target built on K/N would rest on a deprecated backend while Mihon tracks Kotlin 2.4.21.
- **GitHub runners**: `macos-13` and `macos-14` images are retired (macos-14 retirement logged from Nov 27, 2026 in actions/runner-images); Intel verification must use `macos-15-intel`/`macos-26-intel`; Apple Silicon via `macos-15`/`macos-26`; Android CI on `ubuntu-24.04`/`ubuntu-26.04`.
- **macOS deployment**: target macOS 13 (Ventura) to cover the required 13.7.8; Xcode runner support for macOS 13 deployment is a Stage 12 verification item.
- **macOS CI minutes**: private-repo macOS runners bill at 10× — budget risk R3 (superseded 2026-11-30: the repository is public and standard hosted runners are free).
- **Android Go**: minSdk 26 matches upstream; 2 GB-device constraints drive the bounded pipelines in ROADMAP §2.

## 6. Upstream compatibility summary (spec §32 Stage 0)

1. Mihon v0.21.3 lineage = compatible foundation with the required compat features intact.
2. The extension APK ecosystem (1.4 API) remains loadable on the v0.21.3 lineage.
3. KMP-shaped modules allow a shared JVM core for macOS; Android-only coupling points exist (e.g., WorkManager) and are handled incrementally (feasibility spike Stage 1, execution Stage 12).
4. The QuickJS binding family is JVM-capable → JS sources can plausibly run on a macOS JVM core (validate in a Stage 12 spike; default off).
5. Suwayomi-Server demonstrates JVM-hosted Mihon extensions and an HTTP client/server split — the working precedent for the macOS architecture.

## 7. Evidence log

- Environment probe: local `scripts/env_probe.sh` output (2026-11-30).
- Repo facts: GitHub REST API responses (create date, empty-repo error, branch list), 2026-11-30.
- Mihon tree @ `5d50c8e`: github.com/mihonapp/mihon root listing; `gradle/libs.versions.toml` @ `e8d716e`; `gradle/mihon.versions.toml` @ `cbb7a90`; `gradle/build-logic/src/main/kotlin/PluginKotlinMultiplatform.kt` @ `e8af937`.
- Release: github.com/mihonapp/mihon/releases/tag/v0.21.3 (2026-10-25).
- Forks: mihon.app/forks; github.com/komikku-app/komikku; github.com/syncyomi/TachiyomiSY; github.com/yomihon/yomihon; github.com/Suwayomi/Suwayomi-Server.
- Runners & targets: github.com/actions/runner-images (README, 2026-11-30); kotlinlang.org/docs/whatsnew23.html; YouTrack KT-78660.
