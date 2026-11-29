# Megumi — Specification Index

The authoritative specification text is held by the product owner (not committed to this repository). This index mirrors its structure so that every document and stage report can reference sections unambiguously. Section numbers below match the source exactly.

## Governance

- **YOUR ROLE** — principal architect/engineer mandate; decide ordinary engineering details, ask only on genuine or irreversible decisions.
- **§1 PRODUCT VISION** — premium OSS cross-platform reader (Android phones/tablets/foldables/Go; macOS Intel + Apple Silicon); Mihon as the Android foundation; design references: MangaFire, Asura Scans, Passportdex.
- **§2 DESIGN DIRECTION** — MangaFire/Asura browsing & reading inspiration; Passportdex-style collection; visual design system.
- **§3 RESEARCH AND UPSTREAM FEATURE INTEGRATION** — investigate Mihon/fork features; integrate only after origin/implementation/dependency/cost/license review.
- **§34 IMPLEMENTATION RULES** — no change without a demonstrated reason; no stubs; honest reporting.
- **§35 FINAL DEFINITION OF DONE** — release checklist.
- **FINAL INSTRUCTION** — execute in stages, report, wait.

## Product & engineering

- **§4 CROSS-PLATFORM ARCHITECTURE**
- **§5 PERFORMANCE AND MEMORY ENGINEERING**
- **§6 READER ENGINE** (incl. advanced reader features)
- **§7 DEDICATED WEBTOON ENGINE**
- **§8 IMAGE ENGINE AND ADAPTIVE LOADING**
- **§9 OCR, SEARCHABLE PAGES AND LANGUAGE TOOLS**
- **§10 PANEL-BY-PANEL READING**

## Library & content

- **§11 LIBRARY AND COLLECTION SYSTEM**
- **§12 DISCOVERY AND HOME EXPERIENCE**
- **§13 TITLE AND CHAPTER INTELLIGENCE**
- **§14 SERIES RELATIONSHIPS AND READING ORDERS**
- **§15 READING LISTS**
- **§16 COLLECTION INTEGRITY SCANNER**
- **§17 SOURCE MIGRATION ASSISTANT**
- **§18 SOURCE AND EXTENSION SYSTEM**
- **§19 LOCAL READING AND FILE FORMATS**
- **§20 DOWNLOADS AND OFFLINE OPERATION**

## Platform & data

- **§21 STORAGE AND LOCAL NETWORK FEATURES**
- **§22 REMOTE LIBRARIES**
- **§23 TRACKERS**
- **§24 READING HISTORY AND STATISTICS**
- **§25 DISPLAY PROFILES**
- **§26 SYSTEM WIDGETS AND QUICK ACTIONS**
- **§27 BACKUPS AND DATA PORTABILITY**
- **§28 READING-PROGRESS CONFLICT RESOLUTION**
- **§29 SECURITY AND PRIVACY**

## Process

- **§30 TESTING**
- **§31 DEVELOPMENT AND GITHUB**
- **§32 STAGED IMPLEMENTATION — MANDATORY** (Stage 0–14; explicit `CONTINUE` gate; stage report required at every gate)
- **§33 MANDATORY STAGE REPORT** (14 fixed sections, ends with the continuation gate line)

## Stages (§32)

| Stage | Title |
| --- | --- |
| 0 | Repository audit and implementation plan |
| 1 | Project foundation and architecture |
| 2 | Core UI and navigation |
| 3 | Local library and data management |
| 4 | Reader foundation |
| 5 | Advanced reader and webtoon engine |
| 6 | Sources and extension compatibility |
| 7 | Downloads and offline operation |
| 8 | Advanced library and discovery |
| 9 | Integrity and migration tools |
| 10 | OCR and advanced reading tools |
| 11 | Backups and interoperability |
| 12 | macOS completion |
| 13 | Widgets, integrations and polish |
| 14 | Final optimization and release preparation |
