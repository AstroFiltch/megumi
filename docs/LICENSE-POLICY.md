# Megumi — License Policy

Adopted: 2026-11-30 (owner decision at the Stage 1 gate; supersedes the Stage 0 Apache-2.0 proposal, which was not ratified).

## Project license

Megumi is distributed under the **GNU General Public License v3.0** ([`LICENSE`](../LICENSE)).

The project license must not be changed without the owner's explicit approval (owner directive, 2026-11-30).

## Incorporating upstream code

1. Apache-2.0 upstream code (Mihon and Apache-2.0 forks) may be incorporated: Apache-2.0 is
   one-way compatible with GPLv3, as published by the Free Software Foundation. The combined work
   is distributed under GPL-3.0; Apache-2.0 components keep their original license and notices.
2. Every imported file keeps its original copyright and license notices. Upstream files at tag
   `v0.21.3` carry their notices at repository level (the upstream `LICENSE` file), so Megumi adds
   a provenance comment header to each imported file recording the upstream path and tag. Nothing
   is removed from imported files.
3. Modified imported files must carry a prominent notice of the change (Apache-2.0 §4(b)), stated
   in the file's provenance header and listed in [`NOTICE.md`](../NOTICE.md).
4. MPL-2.0 projects (Suwayomi-Server) remain reference-only: no code copying.
5. No dependency under a license incompatible with GPL-3.0 may be introduced. Current runtime
   dependency licenses: Apache-2.0 — all compatible.

## Inventory obligations

- [`NOTICE.md`](../NOTICE.md) lists every third-party work incorporated at the source level, with
  the upstream tag and the exact file list.
- [`docs/THIRD-PARTY-NOTICES.md`](THIRD-PARTY-NOTICES.md) carries the required license texts
  (currently Apache-2.0) and the dependency license table.
- A generated, exhaustive dependency inventory (aboutlibraries) replaces the hand-maintained table
  in a later stage; until then the hand-maintained inventory is updated with every new dependency.

## Provenance

- Upstream reference: `mihonapp/mihon`, tag `v0.21.3`, commit `feadad5e1e2bf638be6e2ca317d11657b09d4596`.
- The authoritative record of what was imported vs. deferred: `docs/ARCHITECTURE.md` §7 (import ledger).
