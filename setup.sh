#!/usr/bin/env bash

# Copyright (c) 2024 Alex313031 / Mercury-Continued contributors.

set -euo pipefail

YEL='\033[1;33m'
CYA='\033[1;96m'
RED='\033[1;31m'
GRE='\033[1;32m'
c0='\033[0m'
bold='\033[1m'

yell() { printf '%s: %b\n' "$0" "$*" >&2; }
die() { yell "${RED}$*${c0}"; exit 1; }

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=version.sh
source "${SCRIPT_DIR}/version.sh"

displayHelp() {
    printf "\n%bPrepare Firefox %s (%s) with Mercury assets, modular patches, and mozconfig.%b\n\n" "${bold}${GRE}" "${FIREFOX_VERSION}" "${FIREFOX_TAG}" "${c0}"
    printf "%bUsage:%b ./setup.sh [target-flag]\n\n" "${bold}${YEL}" "${c0}"
    printf "Target flags:\n"
    printf "  --smoke          CI smoke build mozconfig (no LTO, no PGO)\n"
    printf "  --linux          Linux x86_64 AVX/AES (default if no flag given)\n"
    printf "  --avx2           Linux x86_64 AVX2 (x86-64-v3)\n"
    printf "  --sse4           Linux x86_64 SSE4.1\n"
    printf "  --sse3           Linux x86_64 SSE3\n"
    printf "  --debug          Linux x86_64 debug\n"
    printf "  --arm64|--raspi  Linux ARM64\n"
    printf "  --win            Windows native x64 AVX/AES\n"
    printf "  --win-avx2       Windows native x64 AVX2\n"
    printf "  --win-sse4       Windows native x64 SSE4.1\n"
    printf "  --win-sse3       Windows native x64 SSE3\n"
    printf "  --win-debug      Windows native x64 debug\n"
    printf "  --cross          Windows x64 MinGW cross-compile\n"
    printf "  --cross-avx2     Windows x64 AVX2 MinGW cross-compile\n"
    printf "  --mac            macOS x64\n"
    printf "  --mac-cross      macOS x64 cross-compile\n"
    printf "  --mac-arm        macOS ARM64\n"
    printf "  --mac-arm-cross  macOS ARM64 cross-compile\n"
    printf "  --help, -h       Show this help\n\n"
    printf "Environment:\n"
    printf "  FX_SRC_DIR       Firefox Git checkout dir (default: %s)\n" "${FX_SRC_DIR}"
    printf "  GOOGLE_API_KEY   Optional Google API key string to write into FX_SRC_DIR/ga\n\n"
}

MOZCONFIG_NAME="mozconfig"
if [[ $# -gt 1 ]]; then
    die "Expected at most one target flag, got $# (run with --help)"
fi

if [[ $# -eq 1 ]]; then
    case "$1" in
        --help|-h)
            displayHelp
            exit 0
            ;;
        --smoke)         MOZCONFIG_NAME="mozconfig-smoke" ;;
        --linux)         MOZCONFIG_NAME="mozconfig" ;;
        --avx2)          MOZCONFIG_NAME="mozconfig-avx2" ;;
        --sse4)          MOZCONFIG_NAME="mozconfig-sse4" ;;
        --sse3)          MOZCONFIG_NAME="mozconfig-sse3" ;;
        --debug)         MOZCONFIG_NAME="mozconfig-debug" ;;
        --arm64|--raspi) MOZCONFIG_NAME="mozconfig-arm64" ;;
        --win)           MOZCONFIG_NAME="mozconfig-win" ;;
        --win-avx2)      MOZCONFIG_NAME="mozconfig-win-avx2" ;;
        --win-sse4)      MOZCONFIG_NAME="mozconfig-win-sse4" ;;
        --win-sse3)      MOZCONFIG_NAME="mozconfig-win-sse3" ;;
        --win-debug)     MOZCONFIG_NAME="mozconfig-win-debug" ;;
        --cross)         MOZCONFIG_NAME="mozconfig-win-cross" ;;
        --cross-avx2)    MOZCONFIG_NAME="mozconfig-win-avx2-cross" ;;
        --mac)           MOZCONFIG_NAME="mozconfig-macos-x64" ;;
        --mac-cross)     MOZCONFIG_NAME="mozconfig-macos-x64-cross" ;;
        --mac-arm)       MOZCONFIG_NAME="mozconfig-macos-arm64" ;;
        --mac-arm-cross) MOZCONFIG_NAME="mozconfig-macos-arm64-cross" ;;
        *)
            die "Unknown option: $1 (run with --help for usage)"
            ;;
    esac
fi

[[ -d "${SCRIPT_DIR}/assets" ]] || die "Missing assets directory: ${SCRIPT_DIR}/assets"
[[ -f "${SCRIPT_DIR}/mozconfigs/${MOZCONFIG_NAME}" ]] || die "Missing mozconfig: ${SCRIPT_DIR}/mozconfigs/${MOZCONFIG_NAME}"

shopt -s nullglob
PATCH_FILES=("${SCRIPT_DIR}"/patches/*.patch)
shopt -u nullglob
[[ ${#PATCH_FILES[@]} -gt 0 ]] || die "No patch files found under ${SCRIPT_DIR}/patches/"

printf "\n%b[1/5] Preparing clean Firefox %s (%s) source tree at %s...%b\n" "${YEL}" "${FIREFOX_VERSION}" "${FIREFOX_TAG}" "${FX_SRC_DIR}" "${c0}"
if [[ ! -d "${FX_SRC_DIR}/.git" ]]; then
    mkdir -p "$(dirname "${FX_SRC_DIR}")"
    git -c core.longpaths=true -c core.autocrlf=false clone \
        --depth 1 \
        --branch "${FIREFOX_TAG}" \
        --single-branch \
        "${FIREFOX_REPO}" "${FX_SRC_DIR}"
else
    git -C "${FX_SRC_DIR}" config core.longpaths true
    git -C "${FX_SRC_DIR}" config core.autocrlf false
    TAG_SHA="$(git -C "${FX_SRC_DIR}" rev-parse -q --verify "refs/tags/${FIREFOX_TAG}^{commit}" || true)"
    if [[ -z "${TAG_SHA}" ]]; then
        git -C "${FX_SRC_DIR}" fetch --depth 1 "${FIREFOX_REPO}" "refs/tags/${FIREFOX_TAG}:refs/tags/${FIREFOX_TAG}"
        TAG_SHA="$(git -C "${FX_SRC_DIR}" rev-parse -q --verify "refs/tags/${FIREFOX_TAG}^{commit}")"
    fi
    HEAD_SHA="$(git -C "${FX_SRC_DIR}" rev-parse HEAD)"
    if [[ "${HEAD_SHA}" != "${TAG_SHA}" ]]; then
        git -C "${FX_SRC_DIR}" checkout -f "${FIREFOX_TAG}"
    fi
    git -C "${FX_SRC_DIR}" reset --hard HEAD
    git -C "${FX_SRC_DIR}" clean -fd -e 'obj-*'
fi

printf "\n%b[2/5] Overlaying Mercury collision-free assets...%b\n" "${YEL}" "${c0}"
cp -r -v "${SCRIPT_DIR}/assets/." "${FX_SRC_DIR}/"

printf "\n%b[3/5] Staging optional Google API keyfile...%b\n" "${YEL}" "${c0}"
if [[ -n "${GOOGLE_API_KEY:-}" ]]; then
    printf '%s\n' "${GOOGLE_API_KEY}" > "${FX_SRC_DIR}/ga"
    printf "Wrote %s/ga from GOOGLE_API_KEY environment variable.\n" "${FX_SRC_DIR}"
elif [[ -f "${SCRIPT_DIR}/mozconfigs/ga" ]]; then
    cp -v "${SCRIPT_DIR}/mozconfigs/ga" "${FX_SRC_DIR}/ga"
else
    printf "No Google API keyfile staged (mozconfigs/ga not present and GOOGLE_API_KEY unset).\n"
fi

printf "\n%b[4/5] Applying modular patches (%d files)...%b\n" "${YEL}" "${#PATCH_FILES[@]}" "${c0}"
for patch_file in "${PATCH_FILES[@]}"; do
    patch_name="$(basename "${patch_file}")"
    printf "%b--> Checking %s%b\n" "${CYA}" "${patch_name}" "${c0}"
    git -C "${FX_SRC_DIR}" apply --check -v "${patch_file}" || die "Patch check failed: ${patch_name}"
    printf "%b--> Applying %s%b\n" "${GRE}" "${patch_name}" "${c0}"
    git -C "${FX_SRC_DIR}" apply -v "${patch_file}" || die "Patch apply failed: ${patch_name}"
done

printf "\n%b[5/5] Installing mozconfigs/%s -> %s/mozconfig...%b\n" "${YEL}" "${MOZCONFIG_NAME}" "${FX_SRC_DIR}" "${c0}"
cp -v "${SCRIPT_DIR}/mozconfigs/${MOZCONFIG_NAME}" "${FX_SRC_DIR}/mozconfig"

MERCURY_REV="$(git -C "${SCRIPT_DIR}" rev-parse HEAD 2>/dev/null || true)"
FX_REV="$(git -C "${FX_SRC_DIR}" rev-parse HEAD 2>/dev/null || true)"
RESOLVED_CHANGESET="${MOZ_SOURCE_CHANGESET:-${changeset:-${MERCURY_REV:-${FX_REV}}}}"
{
    printf '\n# Auto-populated Git source metadata (generated by setup.sh)\n'
    if [[ -n "${RESOLVED_CHANGESET}" ]]; then
        printf 'export MOZ_SOURCE_CHANGESET="%s"\n' "${RESOLVED_CHANGESET}"
    fi
    if [[ -n "${FX_REV}" ]]; then
        printf 'export MOZ_SOURCE_GIT_REPO="%s"\n' "${FIREFOX_REPO%.git}"
        printf 'export MOZ_SOURCE_GIT_CHANGESET="%s"\n' "${FX_REV}"
    fi
} >> "${FX_SRC_DIR}/mozconfig"

printf "\n%bSetup complete for Mercury (Firefox %s / %s)!%b\n" "${bold}${GRE}" "${FIREFOX_VERSION}" "${MOZCONFIG_NAME}" "${c0}"
