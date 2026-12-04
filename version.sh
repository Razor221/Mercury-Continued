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

FIREFOX_VERSION="161.0.1"
FIREFOX_TAG="FIREFOX_161_0_1_RELEASE"
FIREFOX_REPO="https://github.com/mozilla-firefox/firefox.git"
MERCURY_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FX_SRC_DIR="${FX_SRC_DIR:-${HG_SRC_DIR:-${MERCURY_DIR}/../firefox-src}}"
HG_SRC_DIR="${FX_SRC_DIR}"

export FIREFOX_VERSION FIREFOX_TAG FIREFOX_REPO MERCURY_DIR FX_SRC_DIR HG_SRC_DIR

# When sourced (e.g. by setup.sh), only export version/path configuration.
if [[ "${BASH_SOURCE[0]}" != "${0}" ]]; then
    return 0
fi

displayHelp() {
    printf "\n%bScript to clone/sync upstream Firefox (%s / %s) via Git.%b\n" "${bold}${GRE}" "${FIREFOX_VERSION}" "${FIREFOX_TAG}" "${c0}"
    printf "%bUsage:%b ./version.sh [--no-bootstrap] [--help|-h]\n\n" "${bold}${YEL}" "${c0}"
    printf "Environment variables:\n"
    printf "  FX_SRC_DIR      Target Firefox source directory (default: %s)\n" "${FX_SRC_DIR}"
    printf "  SKIP_BOOTSTRAP  Set to 1 to skip ./mach bootstrap\n\n"
}

NO_BOOTSTRAP="${SKIP_BOOTSTRAP:-0}"
while [[ $# -gt 0 ]]; do
    case "$1" in
        --help|-h)
            displayHelp
            exit 0
            ;;
        --no-bootstrap)
            NO_BOOTSTRAP=1
            shift
            ;;
        *)
            die "Unknown option: $1 (run with --help for usage)"
            ;;
    esac
done

printf "\n%bSyncing upstream Firefox %s (%s) into %s...%b\n\n" "${YEL}" "${FIREFOX_VERSION}" "${FIREFOX_TAG}" "${FX_SRC_DIR}" "${c0}"

if [[ ! -d "${FX_SRC_DIR}/.git" ]]; then
    mkdir -p "$(dirname "${FX_SRC_DIR}")"
    git -c core.longpaths=true -c core.autocrlf=false clone \
        --depth 1 \
        --branch "${FIREFOX_TAG}" \
        --single-branch \
        "${FIREFOX_REPO}" "${FX_SRC_DIR}"
else
    rm -rf "${FX_SRC_DIR}"/obj-*
    git -C "${FX_SRC_DIR}" config core.longpaths true
    git -C "${FX_SRC_DIR}" config core.autocrlf false
    if ! git -C "${FX_SRC_DIR}" rev-parse -q --verify "refs/tags/${FIREFOX_TAG}^{commit}" >/dev/null 2>&1; then
        git -C "${FX_SRC_DIR}" fetch --depth 1 "${FIREFOX_REPO}" "refs/tags/${FIREFOX_TAG}:refs/tags/${FIREFOX_TAG}"
    fi
    git -C "${FX_SRC_DIR}" checkout -f "${FIREFOX_TAG}"
    git -C "${FX_SRC_DIR}" reset --hard "${FIREFOX_TAG}"
    git -C "${FX_SRC_DIR}" clean -fdx
fi

if [[ "${NO_BOOTSTRAP}" != "1" ]]; then
    printf "\n%bRunning ./mach --no-interactive bootstrap --application-choice=browser...%b\n" "${GRE}" "${c0}"
    (cd "${FX_SRC_DIR}" && ./mach --no-interactive bootstrap --application-choice=browser)
fi

printf "\n%bDone! %bYou can now run ./setup.sh%b\n" "${GRE}" "${YEL}" "${c0}"
