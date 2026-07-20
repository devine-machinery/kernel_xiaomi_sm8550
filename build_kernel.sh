#!/bin/bash
# devine-machinery — Xiaomi 13 (fuxi) / SM8550 kernel helper
# Variants: clean (main) | ksu (KernelSU + SUSFS, if branch exists)

set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)"
cd "$SCRIPT_DIR"

PROJECT="devine-machinery"
CLEAN_BRANCH="main"
KSU_BRANCH="ksu"
EXPECTED_RELEASE="5.15.202-devine-machinery"

usage() {
  cat <<EOF
${PROJECT} kernel helper (fuxi / sm8550)

Usage: $0 <command> [args]

Commands:
  switch <clean|ksu>   Checkout variant branch
  build                Hint: build via Android (m kernel)
  build-all            Hint: full ROM build
  status               Branch + expected uname -r
  ensure-brand         Force LOCALVERSION=-devine-machinery in fuxi_GKI.config

Expected release: ${EXPECTED_RELEASE}
EOF
}

get_current_variant() {
  local branch
  branch=$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo unknown)
  case "$branch" in
    "$CLEAN_BRANCH") echo "clean" ;;
    "$KSU_BRANCH")   echo "ksu" ;;
    *)               echo "unknown ($branch)" ;;
  esac
}

ensure_brand() {
  local cfg="arch/arm64/configs/vendor/fuxi_GKI.config"
  [[ -f "$cfg" ]] || { echo "missing $cfg"; return 1; }
  if grep -q '^CONFIG_LOCALVERSION=' "$cfg"; then
    sed -i 's|^CONFIG_LOCALVERSION=.*|CONFIG_LOCALVERSION="-devine-machinery"|' "$cfg"
  else
    echo 'CONFIG_LOCALVERSION="-devine-machinery"' >>"$cfg"
  fi
  : >.scmversion 2>/dev/null || true
  echo "=== ${PROJECT}: LOCALVERSION=-devine-machinery → ${EXPECTED_RELEASE} ==="
}

cmd_switch() {
  local variant="${1:-}"
  case "$variant" in
    clean)
      echo "Switching to clean (${CLEAN_BRANCH})..."
      git checkout "$CLEAN_BRANCH"
      ensure_brand
      ;;
    ksu)
      echo "Switching to ksu (${KSU_BRANCH})..."
      git checkout "$KSU_BRANCH"
      ensure_brand
      ;;
    *)
      echo "Error: use clean or ksu"
      exit 1
      ;;
  esac
  echo "Now: branch=$(git rev-parse --abbrev-ref HEAD) variant=$(get_current_variant)"
}

cmd_status() {
  echo "project:  ${PROJECT}"
  echo "branch:   $(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo n/a)"
  echo "variant:  $(get_current_variant)"
  echo "release:  ${EXPECTED_RELEASE}"
  grep -E '^CONFIG_LOCALVERSION=' arch/arm64/configs/vendor/fuxi_GKI.config 2>/dev/null || true
  git remote -v 2>/dev/null || true
}

cmd_build() {
  ensure_brand
  echo "Build ${PROJECT} via Android tree:"
  echo "  cd \"\${ANDROID_BUILD_TOP:-\$HOME/android}\""
  echo "  source build/envsetup.sh && lunch lineage_fuxi-userdebug"
  echo "  m kernel -j\$(nproc)"
  if [[ -n "${ANDROID_BUILD_TOP:-}" ]]; then
    echo "ANDROID_BUILD_TOP=$ANDROID_BUILD_TOP — run: m kernel"
  fi
}

cmd_build_all() {
  ensure_brand
  echo "Full ROM (devine-machinery kernel 5.15):"
  echo "  KERNEL_LINE=5.15 bash ~/android/build-fuxi.sh"
  echo "  # or: bash ~/android/build-evox-5.15.sh"
}

case "${1:-}" in
  switch)     shift; cmd_switch "$@" ;;
  build)      cmd_build ;;
  build-all)  cmd_build_all ;;
  status)     cmd_status ;;
  ensure-brand) ensure_brand ;;
  -h|--help|help|"") usage ;;
  *) echo "Unknown: $1"; usage; exit 1 ;;
esac
