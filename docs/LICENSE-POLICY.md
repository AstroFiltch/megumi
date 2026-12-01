# Megumi — License Policy

Adopted: 2026-11-30 (owner decision at the Stage 1 gate; supersedes the Stage 0 Apache-2.0 proposal, which was not ratified).

## Project license

Megumi is distributed under the **GNU General Public License v3.0** ([`LICENSE`](../LICENSE)).

The project license must not be changed without the owner's explicit approval (owner directive, 2026-11-30).

## Incorporating upstream code

1. Apache-2.0 upstream code (Mihon and Apache-2.0 forks) may be incorporated: Apache-2.0 is
   one-way compatible with GPLv3, as published by the Free Software Foundation. The combined work
   is distributed under GPL-3.0; Apache-2.0 components keep their original license and notices.
2. Imported upstream files are kept pristine (no per-file headers). Compliance is carried by:
   the upstream Apache-2.0 text retained verbatim at `licenses/mihon-Apache-2.0.txt`; the
   per-run import record `docs/UPSTREAM.md` (ADR-0002); the attribution in `NOTICE.md`; and,
   for any imported file the Megumi transform modifies, a prominent notice of the change
   (Apache-2.0 §4(b)) recorded in the commit history and in `docs/UPSTREAM.md`. Nothing is
   removed from imported files.
3. MPL-2.0 projects (Suwayomi-Server) remain reference-only: no code copying.
4. No dependency under a license incompatible with GPL-3.0 may be introduced. Current runtime
   dependency licenses: Apache-2.0 — all compatible.

## Inventory obligations

- [`NOTICE.md`](../NOTICE.md) attributes the upstream source import and lists every third-party
  dependency incorporated, with the upstream tag and transform deviations.
- [`docs/THIRD-PARTY-NOTICES.md`](THIRD-PARTY-NOTICES.md) carries the required license texts
  (currently Apache-2.0) and the dependency license table.
- [`docs/UPSTREAM.md`](UPSTREAM.md) is the authoritative, generated record of each import run
  (ADR-0002): resolved commit, tag object, archive hash, exclusions, patches, and seed.
- A generated, exhaustive dependency inventory (aboutlibraries) replaces the hand-maintained table
  in a later stage; until then the hand-maintained inventory is updated with every new dependency.

## Provenance

- Upstream reference: `mihonapp/mihon`, tag `v0.21.3`, commit `feadad5e1e2bf638be6e2ca317d11657b09d4596`.
- The authoritative record of what was imported and how: [`docs/UPSTREAM.md`](UPSTREAM.md)
  (generated per import run, ADR-0002) and [`docs/adr/ADR-0002.md`](adr/ADR-0002.md).
