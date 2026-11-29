# NOTICE — Megumi

Megumi is licensed under the **GNU General Public License v3.0** (see [`LICENSE`](LICENSE)).

Copyright (c) 2026 Ahmed Rashid (AstroFiltch) and Megumi contributors.

## Third-party code incorporated in this repository

### Mihon — Apache License 2.0

Portions of this project are derived from [Mihon](https://github.com/mihonapp/mihon),
Copyright Mihon contributors, licensed under the Apache License, Version 2.0.
Imported at upstream tag `v0.21.3` (commit `feadad5e1e2bf638be6e2ca317d11657b09d4596`).

Imported files (verbatim unless a deviation is noted in the file's provenance header):

- `core/source-api/src/main/kotlin/eu/kanade/tachiyomi/source/Source.kt`
- `core/source-api/src/main/kotlin/eu/kanade/tachiyomi/source/CatalogueSource.kt`
- `core/source-api/src/main/kotlin/eu/kanade/tachiyomi/source/UnmeteredSource.kt`
- `core/source-api/src/main/kotlin/eu/kanade/tachiyomi/source/SourceFactory.kt`
- `core/source-api/src/main/kotlin/eu/kanade/tachiyomi/source/model/SManga.kt`
- `core/source-api/src/main/kotlin/eu/kanade/tachiyomi/source/model/SMangaImpl.kt`
- `core/source-api/src/main/kotlin/eu/kanade/tachiyomi/source/model/SMangaUpdate.kt`
- `core/source-api/src/main/kotlin/eu/kanade/tachiyomi/source/model/SChapter.kt`
- `core/source-api/src/main/kotlin/eu/kanade/tachiyomi/source/model/SChapterImpl.kt`
- `core/source-api/src/main/kotlin/eu/kanade/tachiyomi/source/model/MangasPage.kt`
- `core/source-api/src/main/kotlin/eu/kanade/tachiyomi/source/model/UpdateStrategy.kt`
- `core/source-api/src/main/kotlin/eu/kanade/tachiyomi/source/model/Filter.kt`
- `core/source-api/src/main/kotlin/eu/kanade/tachiyomi/network/ProgressListener.kt` (upstream `core/common/.../network/ProgressListener.kt`, required by Page.kt)
- `core/source-api/src/main/kotlin/tachiyomi/core/common/util/lang/RxCoroutineBridge.kt` (upstream `core/common/.../util/lang/RxCoroutineBridge.kt`, required by CatalogueSource.kt)
- `core/source-api/src/main/kotlin/mihon/core/common/extensions/JsonObject.kt` (upstream `core/common/.../extensions/JsonObject.kt`, provides `JsonObject.EMPTY` referenced by SMangaImpl/SChapterImpl)
- `core/source-api/src/main/kotlin/eu/kanade/tachiyomi/source/model/FilterList.kt` (one deviation: Compose `@Stable` annotation removed — Compose runtime is not part of the JVM core; documented in file header)
- `core/source-api/src/main/kotlin/eu/kanade/tachiyomi/source/model/Page.kt` (one deviation: `android.net.Uri` replaced with `java.net.URI` — JVM core; documented in file header)

These files remain under the Apache License, Version 2.0 (full text in
[`docs/THIRD-PARTY-NOTICES.md`](docs/THIRD-PARTY-NOTICES.md)). The Megumi work as a whole is
distributed under GPL-3.0; the Apache-2.0 components within it retain their original license and
notices, per the GPL compatibility rules published by the Free Software Foundation.

## Third-party dependencies (runtime)

| Dependency | License |
| --- | --- |
| OkHttp 5.5.1 (core; mockwebserver3 is test-only) | Apache-2.0 |
| kotlinx-coroutines 1.11.0 | Apache-2.0 |
| kotlinx-serialization 1.12.0 | Apache-2.0 |
| RxJava 1.3.8 (`io.reactivex:rxjava` — extension-API compatibility) | Apache-2.0 |
| SQLDelight 2.4.1 + sqlite-3-38 dialect + sqlite-driver | Apache-2.0 |
| AndroidX (activity-compose, compose-bom-beta, material3, ui) | Apache-2.0 |

Test-only dependencies (JUnit Jupiter 6 — EPL-2.0; Kotest assertions 6.2.6 — Apache-2.0; OkHttp
MockWebServer 5.5.1 — Apache-2.0) are not distributed to end users.

A generated, exhaustive dependency inventory (aboutlibraries) replaces the hand-maintained table
in a later stage. Until then this file is updated by hand with every new dependency, per
[`docs/LICENSE-POLICY.md`](docs/LICENSE-POLICY.md).
