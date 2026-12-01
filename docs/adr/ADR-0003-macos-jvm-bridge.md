# ADR-0003 — macOS architecture: native UI over an embedded JVM core

Status: Accepted (ratified by the owner, 2026-11-30)
Supersedes: the Stage 0 draft KMP/CMP shared-UI evaluation
Related: docs/ARCHITECTURE.md §2/§5/§6 (D2, D3), docs/ROADMAP.md R1/R6/R7, ADR-0002

## Context

Spec §4 requires Megumi on macOS (Intel and Apple Silicon) with a genuinely
native-feeling experience, while §5 sets memory budgets that must be **measured,
not assumed** (owner condition on D2/D3). The upstream core is KMP-shaped but
Android-only in effect, and Kotlin/Native `macosX64` — the only K/N route to
Intel — is tier 3 and deprecated as of Kotlin 2.3 (YouTrack KT-78660), while the
toolchain tracks Kotlin 2.4.21. The deployment target is macOS 13.0, covering
the owner's Intel 13.7.8 floor; GitHub's macos-13/14 images are retired, so
Intel CI runs on `macos-15-intel`.

## Decision

Share the core, not the UI:

- Android keeps Compose (Mihon UI).
- macOS gets a SwiftUI/AppKit UI (deployment target macOS 13.0) over a
  Kotlin/JVM core service embedded in the app, bridged over localhost with a
  versioned JSON contract (`core/bridge`, mirrored in Swift by
  `macos/MegumiBridgeKit`). Suwayomi-Server (MPL-2.0, reference-only) proves the
  Mihon source/extension stack runs headless on a JVM.
- Stage 1 delivers the bridge contract and its tests on all three CI runners as
  the standing compile-and-run gate; the dedicated shared JVM core extraction
  (`jvm()` targets in `data`/`domain`) remains the Stage 12 spike (R7).

## Alternatives rejected

1. **Compose Multiplatform shared UI** — runs on the JVM (Intel-capable) but
   fails the native-UX bar (menus, toolbars, window management, system
   integration) of §4 and forces the skiko + Compose runtime onto Android Go
   devices.
2. **Kotlin/Native macosArm64-only** — abandons the required Intel target.
3. **Pure-Swift duplicate logic** — highest long-term maintenance cost; two
   implementations of every business rule.

## Consequences

- Positive: one business core; native UX on both platforms; Intel path with no
  deprecated backend; the contract tests run on every push from day one.
- Negative/risks: JVM overhead on Intel must be **measured** (Stage 12, owner
  condition; budget: cold launch ≤2.5 s, idle RSS ≤400 MB incl. core); an
  embedded JRE choice is deferred to Stage 12; the localhost bridge adds a
  serialization layer whose compatibility is pinned by cross-language tests.
- Intel 13.7.8 runtime verification additionally requires an owner-side smoke
  test on a real device before release (R6) — CI cannot provide that.
