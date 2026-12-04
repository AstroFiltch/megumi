# Megumi

Megumi is a premium-quality, open-source, cross-platform manga, manhwa, manhua and comic reader for Android and macOS.

- **License:** GPL-3.0 ([`LICENSE`](LICENSE)). Megumi incorporates code from [Mihon](https://github.com/mihonapp/mihon) (Apache-2.0); per-file attribution and the third-party license inventory live in [`NOTICE.md`](NOTICE.md) and [`docs/THIRD-PARTY-NOTICES.md`](docs/THIRD-PARTY-NOTICES.md).
- **Repository:** public. `main` is reserved for release snapshots; **all development happens on [`develop`](https://github.com/AstroFiltch/megumi/tree/develop)**.
- **CI:** GitHub Actions, standard hosted runners only. Android on `ubuntu-24.04`; shared Kotlin/JVM core tests plus Swift checks on `macos-15-intel` and `macos-15`. Checks run automatically on every push and pull request targeting `develop`.
- **Documentation:** `docs/` on `develop` (audit, architecture, roadmap, spec index, stage reports).
- **Product specification:** maintained by the product owner; indexed in `docs/SPEC-INDEX.md`.
