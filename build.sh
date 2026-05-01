#!/usr/bin/env bash
# build.sh - Create CWGen distribution archives.
#
# Usage:
#   build.sh [options]
#
# Examples:
#   build.sh
#   build.sh --target ./target

set -euo pipefail

# ============================================================================
# 1. CONSTANTS
# ============================================================================

readonly SCRIPT_NAME="$(basename "$0")"
readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd -P)"
readonly DEFAULT_SOURCE_DIR="$SCRIPT_DIR"
readonly DEFAULT_TARGET_DIR="$SCRIPT_DIR/target"
readonly DIST_NAME="cwgen"
readonly REQUIRED_PATHS="README.md CHANGELOG.md install install.bat build.sh bin config"

# ============================================================================
# 2. HELPER FUNCTIONS
# ============================================================================

usage() {
  cat <<'USAGE'
Create CWGen distribution archives.

Usage:
  build.sh [options]

Options:
  -s, --source <dir>     Source repository root. Default: current script folder.
  -t, --target <dir>     Target output directory. Default: ./target.
  -h, --help             Show this help.

Outputs:
  target/cwgen.tar.gz
  target/cwgen.zip       Created when zip is available.
USAGE
}

info() {
  printf '\033[1;34m[INFO]\033[0m %s\n' "$*"
}

warn() {
  printf '\033[1;33m[WARN]\033[0m %s\n' "$*" >&2
}

error() {
  printf '\033[1;31m[ERROR]\033[0m %s\n' "$*" >&2
  exit 1
}

ok() {
  printf '\033[1;32m[OK]\033[0m %s\n' "$*"
}

require_command() {
  local command_name="$1"
  command -v "$command_name" >/dev/null 2>&1 || error "Required command not found: $command_name"
}

require_value() {
  local option_name="$1"
  local option_value="${2:-}"

  [[ -n "$option_value" ]] || error "Option $option_name requires a value"
  [[ "$option_value" != -* ]] || error "Option $option_name requires a value"
}

expand_path() {
  local input_path="$1"

  if [[ "$input_path" == "~" ]]; then
    printf '%s\n' "$HOME"
  elif [[ "${input_path:0:2}" == "~/" ]]; then
    printf '%s/%s\n' "$HOME" "${input_path:2}"
  else
    printf '%s\n' "$input_path"
  fi
}

absolute_path() {
  local input_path
  input_path="$(expand_path "$1")"

  case "$input_path" in
    /* | [A-Za-z]:/* | [A-Za-z]:\\* | //*)
      printf '%s\n' "$input_path"
      ;;
    *)
      printf '%s/%s\n' "$PWD" "$input_path"
      ;;
  esac
}

# ============================================================================
# 3. VARIABLES FOR COMMAND INPUT
# ============================================================================

ARG_SOURCE_DIR="$DEFAULT_SOURCE_DIR"
ARG_TARGET_DIR="$DEFAULT_TARGET_DIR"

# ============================================================================
# 4. INPUT PARSING LOOP
# ============================================================================

while [[ $# -gt 0 ]]; do
  case "$1" in
    --source | -s)
      require_value "$1" "${2:-}"
      ARG_SOURCE_DIR="$2"
      shift 2
      ;;
    --target | -t)
      require_value "$1" "${2:-}"
      ARG_TARGET_DIR="$2"
      shift 2
      ;;
    --help | -h)
      usage
      exit 0
      ;;
    *)
      error "Invalid parameter: $1"
      ;;
  esac
done

# ============================================================================
# 5. EXECUTION FUNCTIONS
# ============================================================================

validate_source_tree() {
  local required_path=""

  for required_path in $REQUIRED_PATHS; do
    [[ -e "$ARG_SOURCE_DIR/$required_path" ]] || error "Missing required path: $ARG_SOURCE_DIR/$required_path"
  done

  [[ -f "$ARG_SOURCE_DIR/bin/cwrgen" ]] || error "Missing bin/cwrgen"
  [[ -f "$ARG_SOURCE_DIR/bin/cwrgen.cmd" ]] || error "Missing bin/cwrgen.cmd"
  [[ -f "$ARG_SOURCE_DIR/bin/cw.sh" ]] || error "Missing bin/cw.sh"
  [[ -f "$ARG_SOURCE_DIR/bin/cwFinish.sh" ]] || error "Missing bin/cwFinish.sh"
  [[ -f "$ARG_SOURCE_DIR/config/cwgen.properties" ]] || error "Missing config/cwgen.properties"
  [[ -f "$ARG_SOURCE_DIR/config/repos.properties" ]] || error "Missing config/repos.properties"
}

prepare_target_directory() {
  mkdir -p "$ARG_TARGET_DIR"
}

create_tar_archive() {
  local archive_file="$ARG_TARGET_DIR/$DIST_NAME.tar.gz"

  info "Creating $archive_file"
  tar -czf "$archive_file" \
    --exclude='config/overrides/*.properties' \
    -C "$ARG_SOURCE_DIR" \
    README.md CHANGELOG.md install install.bat build.sh bin config
}

create_zip_archive() {
  local archive_file="$ARG_TARGET_DIR/$DIST_NAME.zip"

  if ! command -v zip >/dev/null 2>&1; then
    warn "zip command not found; skipping zip archive"
    return 0
  fi

  info "Creating $archive_file"
  (
    cd "$ARG_SOURCE_DIR"
    zip -qr "$archive_file" README.md CHANGELOG.md install install.bat build.sh bin config -x 'config/overrides/*.properties'
  )
}

# ============================================================================
# 6. REQUIRED ARGUMENTS CHECK
# ============================================================================

require_command tar

ARG_SOURCE_DIR="$(absolute_path "$ARG_SOURCE_DIR")"
ARG_TARGET_DIR="$(absolute_path "$ARG_TARGET_DIR")"

[[ -d "$ARG_SOURCE_DIR" ]] || error "Source directory does not exist: $ARG_SOURCE_DIR"

# ============================================================================
# 7. DISPATCH
# ============================================================================

validate_source_tree
prepare_target_directory
create_tar_archive
create_zip_archive

# ============================================================================
# 8. COMPLETED
# ============================================================================

echo ""
ok "Distribution archives generated in $ARG_TARGET_DIR"
exit 0
