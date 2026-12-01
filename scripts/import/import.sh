#!/usr/bin/env bash
# Megumi — CI-driven upstream import (ADR-0002).
#
# Downloads the pinned Mihon v0.21.3 archive, verifies the provenance triple
# (archive SHA-256, tag object, commit), copies the tree into this repository
# with the explicit exclusion list (ADR-0001), retains the upstream Apache-2.0
# text verbatim, applies the authored patches, copies the Megumi seed modules,
# sanity-checks the result, records everything in docs/UPSTREAM.md, commits,
# and pushes branch import/mihon-v0.21.3.
#
# Safety properties (binding):
#   * no force-push — the target branch only ever fast-forwards;
#   * idempotent — if the remote branch tip already has the exact result tree,
#     the script exits 0 without pushing;
#   * transactional — nothing is pushed until every verification passed;
#   * no token is echoed, logged, or passed as a command-line argument — the
#     push reuses the credentials actions/checkout persisted for the origin.
set -euo pipefail

# ---- pinned provenance (ARCHITECTURE.md §7; re-verified 2026-12-01) ----
MIHON_TAG="v0.21.3"
MIHON_COMMIT="feadad5e1e2bf638be6e2ca317d11657b09d4596"
MIHON_TAG_OBJECT="aa2fd41232a0df39eb1197797e07ec81b89b9521"
ARCHIVE_SHA256="5707c207e2cad5d867c6c0f4f3e33255c344f16453ffae6c9b616160504ad95e"
UPSTREAM_REPO="https://github.com/mihonapp/mihon"
IMPORT_BRANCH="import/mihon-v0.21.3"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
WORK="${MEGUMI_IMPORT_WORK:-/tmp/megumi-import}"

echo "[import] repository root: ${REPO_ROOT}"
echo "[import] upstream: mihonapp/mihon tag ${MIHON_TAG}"

# ---- 0. preflight ----
command -v git >/dev/null || { echo "git missing"; exit 1; }
command -v curl >/dev/null || { echo "curl missing"; exit 1; }
command -v sha256sum >/dev/null || command -v shasum >/dev/null || { echo "no sha256 tool"; exit 1; }
sha256() { if command -v sha256sum >/dev/null; then sha256sum "$1" | cut -d' ' -f1; else shasum -a 256 "$1" | cut -d' ' -f1; fi; }

rm -rf "${WORK}"
mkdir -p "${WORK}"

# ---- 1. download + verify archive ----
ARCHIVE="${WORK}/mihon-${MIHON_TAG}.tar.gz"
echo "[import] downloading tag archive"
curl -fsSL --retry 3 -o "${ARCHIVE}" "${UPSTREAM_REPO}/archive/refs/tags/${MIHON_TAG}.tar.gz"
ACTUAL_SHA="$(sha256 "${ARCHIVE}")"
if [ "${ACTUAL_SHA}" != "${ARCHIVE_SHA256}" ]; then
    echo "[import] FATAL: archive SHA-256 mismatch (got ${ACTUAL_SHA}, expected ${ARCHIVE_SHA256})"
    exit 1
fi
echo "[import] archive SHA-256 verified: ${ACTUAL_SHA}"

# ---- 2. verify tag object + commit via shallow fetch ----
git init -q "${WORK}/tagcheck"
git -C "${WORK}/tagcheck" fetch -q --depth 1 "${UPSTREAM_REPO}" \
    "refs/tags/${MIHON_TAG}:refs/tags/${MIHON_TAG}"
RESOLVED_COMMIT="$(git -C "${WORK}/tagcheck" rev-parse "${MIHON_TAG}^{commit}")"
RESOLVED_TAGOBJ="$(git -C "${WORK}/tagcheck" rev-parse "${MIHON_TAG}")"
if [ "${RESOLVED_COMMIT}" != "${MIHON_COMMIT}" ]; then
    echo "[import] FATAL: commit mismatch (got ${RESOLVED_COMMIT}, expected ${MIHON_COMMIT})"
    exit 1
fi
if [ "${RESOLVED_TAGOBJ}" != "${MIHON_TAG_OBJECT}" ]; then
    echo "[import] FATAL: tag object mismatch (got ${RESOLVED_TAGOBJ}, expected ${MIHON_TAG_OBJECT})"
    exit 1
fi
echo "[import] tag object + commit verified"

# ---- 3. extract ----
mkdir -p "${WORK}/src"
tar -xzf "${ARCHIVE}" -C "${WORK}/src" --strip-components=1
SRC_FILES="$(find "${WORK}/src" -type f | wc -l | tr -d ' ')"
echo "[import] extracted upstream tree: ${SRC_FILES} files"

# ---- 4. copy tree into the repository (explicit exclusion list, ADR-0001) ----
# Exclusions (ADR-0001, disclosed 2026-12-01): upstream governance-replaced meta.
# Everything else lands, including binaries and the Gradle wrapper jar.
echo "[import] copying tree (ADR-0001 exclusion list)"
tar -C "${WORK}/src" -cf - \
    --exclude=./README.md \
    --exclude=./LICENSE \
    --exclude=./.github \
    --exclude=./app/google-services.json \
    --exclude=./CHANGELOG.md \
    --exclude=./CONTRIBUTING.md \
    --exclude=./CODE_OF_CONDUCT.md \
    --exclude=./.idea \
    --exclude=./fastlane \
    . | tar -C "${REPO_ROOT}" -xf -
mkdir -p "${REPO_ROOT}/licenses"
cp "${WORK}/src/LICENSE" "${REPO_ROOT}/licenses/mihon-Apache-2.0.txt"
echo "[import] upstream Apache-2.0 text retained at licenses/mihon-Apache-2.0.txt"

# ---- 5. apply patches (check first, then apply — abort on any mismatch) ----
for PATCH in detach-telemetry.patch branding.patch; do
    echo "[import] git apply --check ${PATCH}"
    git -C "${REPO_ROOT}" apply --check "${SCRIPT_DIR}/${PATCH}"
done
git -C "${REPO_ROOT}" apply "${SCRIPT_DIR}/detach-telemetry.patch"
git -C "${REPO_ROOT}" apply "${SCRIPT_DIR}/branding.patch"
echo "[import] patches applied"

# ---- 6. copy Megumi seed modules ----
cp -R "${SCRIPT_DIR}/seed/core/bridge" "${REPO_ROOT}/core/bridge"
mkdir -p "${REPO_ROOT}/macos"
cp -R "${SCRIPT_DIR}/seed/macos/MegumiBridgeKit" "${REPO_ROOT}/macos/MegumiBridgeKit"
echo "[import] seed copied: core/bridge, macos/MegumiBridgeKit"

# ---- 7. sanity checks (all must pass; nothing is pushed on failure) ----
fail() { echo "[import] SANITY FAILED: $1"; exit 1; }
[ -f "${REPO_ROOT}/gradlew" ] || fail "gradlew missing"
[ -f "${REPO_ROOT}/gradle/wrapper/gradle-wrapper.jar" ] || fail "gradle-wrapper.jar missing"
grep -q 'include(":core:bridge")' "${REPO_ROOT}/settings.gradle.kts" || fail ":core:bridge not included"
grep -q 'rootProject.name = "Megumi"' "${REPO_ROOT}/settings.gradle.kts" || fail "rootProject.name not rebranded"
grep -q 'applicationId = "app.megumi"' "${REPO_ROOT}/app/build.gradle.kts" || fail "applicationId not rebranded"
grep -q '<string name="app_name" translatable="false">Megumi</string>' \
    "${REPO_ROOT}/i18n/src/commonMain/moko-resources/base/strings.xml" || fail "app_name not rebranded"
grep -q '^include-telemetry=false' "${REPO_ROOT}/gradle.properties" || fail "telemetry not pinned off (gradle.properties)"
grep -q 'includeTelemetry: Boolean = false' \
    "${REPO_ROOT}/gradle/build-logic/src/main/kotlin/mihon/gradle/BuildConfig.kt" \
    || fail "telemetry not pinned off (BuildConfig)"
grep -q 'src/noop/AndroidManifest.xml' "${REPO_ROOT}/telemetry/build.gradle.kts" \
    || fail "telemetry noop manifest path not set"
if grep -q 'AndroidManifext' "${REPO_ROOT}/telemetry/build.gradle.kts"; then
    fail "upstream manifest typo still present in telemetry/build.gradle.kts"
fi
[ -f "${REPO_ROOT}/core/bridge/build.gradle.kts" ] || fail "core/bridge module missing"
[ -f "${REPO_ROOT}/macos/MegumiBridgeKit/Package.swift" ] || fail "MegumiBridgeKit missing"
[ -f "${REPO_ROOT}/licenses/mihon-Apache-2.0.txt" ] || fail "upstream license retention missing"
[ ! -f "${REPO_ROOT}/app/google-services.json" ] || fail "google-services.json was not excluded"
[ ! -d "${REPO_ROOT}/telemetry/src/firebase" ] || fail "telemetry firebase variant still present"
# No Firebase artifact, plugin id, or catalog entry may remain in any build script.
if grep -rqiE "firebase|crashlytics|com\.google\.gms" \
      --include="*.kts" --include="*.toml" --include="*.properties" \
      --exclude-dir=".git" --exclude-dir="build-logic" \
      "${REPO_ROOT}/build.gradle.kts" "${REPO_ROOT}/settings.gradle.kts" \
      "${REPO_ROOT}/gradle.properties" "${REPO_ROOT}/gradle/libs.versions.toml" \
      "${REPO_ROOT}/telemetry" "${REPO_ROOT}/app/build.gradle.kts"; then
    fail "a Firebase reference remains in build scripts"
fi
echo "[import] sanity checks passed"

# ---- 8. record provenance in docs/UPSTREAM.md ----
# The record is deliberately deterministic (tag, commit, tag object, archive hash
# are pinned constants): a re-run of the import produces a byte-identical tree,
# which is what makes the push idempotent. Run metadata (timestamp, runner,
# changed-path count) goes to the CI log, not into the committed file.
UPSTREAM_MD="${REPO_ROOT}/docs/UPSTREAM.md"
cat > "${UPSTREAM_MD}" <<EOF
# Upstream import record (ADR-0002)

This file is generated by \`scripts/import/import.sh\`; do not edit by hand.

| Field | Value |
| --- | --- |
| Upstream | mihonapp/mihon |
| Tag | \`${MIHON_TAG}\` |
| Commit | \`${MIHON_COMMIT}\` |
| Tag object | \`${MIHON_TAG_OBJECT}\` |
| Archive SHA-256 | \`${ARCHIVE_SHA256}\` |

Every import run re-verifies this provenance triple (archive hash, tag object,
commit) before any write; the run log carries the timestamp, runner and
changed-path count.

## Transform applied

1. Full upstream tree copied, excluding upstream governance-replaced meta:
   \`README.md\`, \`LICENSE\`, \`.github/**\`, \`app/google-services.json\`,
   \`CHANGELOG.md\`, \`CONTRIBUTING.md\`, \`CODE_OF_CONDUCT.md\`, \`.idea/\`,
   \`fastlane/\` (ADR-0001 exclusion list, disclosed 2026-12-01). The upstream
   Apache-2.0 text is retained verbatim at \`licenses/mihon-Apache-2.0.txt\`.
2. \`detach-telemetry.patch\` (D6): \`include-telemetry=false\` pinned in
   \`gradle.properties\` and \`includeTelemetry\` hard-pinned to \`false\` in
   build-logic \`BuildConfig.kt\`; Firebase plugin applications, catalog entries
   and the Crashlytics build block removed; \`telemetry/build.gradle.kts\`
   reduced to the unconditional noop variant — with the upstream
   \`AndroidManifext.xml\` manifest-path typo corrected (disclosed deviation,
   ARCHITECTURE §7); \`telemetry/src/firebase/**\` deleted.
3. \`branding.patch\`: \`rootProject.name\` = Megumi; \`:core:bridge\` included;
   \`applicationId\` = \`app.megumi\`; \`app_name\` = Megumi.
4. Megumi seed copied: \`core/bridge/**\` (bridge contract v1 + tests) and
   \`macos/MegumiBridgeKit/**\` (SwiftPM mirror).

Upstream files are kept pristine (no per-file headers); provenance is carried by
this record, the retained Apache-2.0 text, \`NOTICE.md\`, and per-file deviation
notes where the Megumi transform modified an upstream file (Apache-2.0 §4(b)).
EOF
echo "[import] docs/UPSTREAM.md written"

# ---- 9. commit ----
GIT_SHA_SHORT="$(echo "${MIHON_COMMIT}" | cut -c1-12)"
git -C "${REPO_ROOT}" add -A
git -C "${REPO_ROOT}" \
    -c user.name="megumi-import-bot" \
    -c user.email="megumi-import-bot@users.noreply.github.com" \
    commit -q -m "import: Mihon ${MIHON_TAG} full tree (commit ${GIT_SHA_SHORT}, archive sha256 ${ARCHIVE_SHA256:0:12}) + Megumi seed (D1, D6, ADR-0002)" \
    -m "Provenance triple verified by scripts/import/import.sh before any write. Telemetry detached (D6); branding applied; core/bridge + MegumiBridgeKit seed added. Docs/UPSTREAM.md records the run. No force-push; branch fast-forwards only."
echo "[import] committed: $(git -C "${REPO_ROOT}" rev-parse --short HEAD)"

# ---- 10. push (fast-forward only; idempotent) ----
git -C "${REPO_ROOT}" fetch -q origin "${IMPORT_BRANCH}" 2>/dev/null || true
if git -C "${REPO_ROOT}" rev-parse -q --verify "origin/${IMPORT_BRANCH}" >/dev/null 2>&1; then
    REMOTE_TREE="$(git -C "${REPO_ROOT}" rev-parse "origin/${IMPORT_BRANCH}^{tree}")"
    LOCAL_TREE="$(git -C "${REPO_ROOT}" rev-parse "HEAD^{tree}")"
    if [ "${REMOTE_TREE}" = "${LOCAL_TREE}" ]; then
        echo "[import] remote branch tip already has the identical tree — nothing to push (idempotent)"
        exit 0
    fi
    if ! git -C "${REPO_ROOT}" merge-base --is-ancestor "origin/${IMPORT_BRANCH}" HEAD; then
        echo "[import] FATAL: refusing non-fast-forward push to ${IMPORT_BRANCH}"
        exit 1
    fi
fi
# actions/checkout persists the workflow GITHUB_TOKEN for the origin remote;
# a plain push uses those credentials. No token is echoed or passed as an argument.
git -C "${REPO_ROOT}" push -q origin "HEAD:refs/heads/${IMPORT_BRANCH}"
echo "[import] pushed HEAD -> refs/heads/${IMPORT_BRANCH}"
echo "[import] DONE"
