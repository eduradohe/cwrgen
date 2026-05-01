#!/usr/bin/env bash
# cwFinish.sh - Copy generated evidence into a final target folder.
#
# Usage:
#   cwFinish.sh --evidence <dir> --target <folder> --output-root <dir> [options]
#
# Examples:
#   cwFinish.sh --evidence ~/workspace/evidence --target 202604 --output-root ~/CWR
#   cwFinish.sh --evidence ./evidence --target april-report --output-root ./target --replace

set -euo pipefail

# ============================================================================
# 1. CONSTANTS
# ============================================================================

readonly SCRIPT_NAME="$(basename "$0")"
readonly DEFAULT_OUTPUT_ROOT="$HOME/CWR"

# ============================================================================
# 2. HELPER FUNCTIONS
# ============================================================================

usage() {
  cat <<'USAGE'
Copy generated evidence into a final target folder.

Usage:
  cwFinish.sh --evidence <dir> --target <folder> [options]

Options:
  -e, --evidence <dir>       Directory containing generated evidence files.
  -t, --target <folder>      Final folder name under output root.
  -o, --output-root <dir>    Root directory for final output. Default: ~/CWR.
      --replace              Replace the target folder when it already exists.
  -D, --debug [value]        Enable debug output. Optional value is accepted for compatibility.
  -h, --help                 Show this help.

Output:
  <output-root>/<target>/evidence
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

debug() {
  [[ "$ARG_DEBUG" == "1" ]] || return 0
  printf '\033[2m[DEBUG]\033[0m %s\n' "$*" >&2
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

safe_remove_target() {
  local target_dir="$1"
  local output_root="$2"

  [[ -n "$target_dir" ]] || error "Refusing to remove an empty target path"
  [[ "$target_dir" != "/" ]] || error "Refusing to remove root directory"
  [[ "$target_dir" != "$output_root" ]] || error "Refusing to remove output root"

  rm -rf -- "$target_dir"
}

# ============================================================================
# 3. VARIABLES FOR COMMAND INPUT
# ============================================================================

ARG_EVIDENCE_DIR=""
ARG_TARGET_FOLDER=""
ARG_OUTPUT_ROOT="$DEFAULT_OUTPUT_ROOT"
ARG_REPLACE="0"
ARG_DEBUG="0"

TARGET_DIR=""
TARGET_EVIDENCE_DIR=""

# ============================================================================
# 4. INPUT PARSING LOOP
# ============================================================================

while [[ $# -gt 0 ]]; do
  case "$1" in
    --evidence | -e)
      require_value "$1" "${2:-}"
      ARG_EVIDENCE_DIR="$2"
      shift 2
      ;;
    --target | -t)
      require_value "$1" "${2:-}"
      ARG_TARGET_FOLDER="$2"
      shift 2
      ;;
    --output-root | -o)
      require_value "$1" "${2:-}"
      ARG_OUTPUT_ROOT="$2"
      shift 2
      ;;
    --replace)
      ARG_REPLACE="1"
      shift
      ;;
    --debug | -D)
      ARG_DEBUG="1"
      shift
      if [[ $# -gt 0 && "$1" =~ ^[0-9]+$ ]]; then
        shift
      fi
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

prepare_target_folder() {
  TARGET_DIR="$ARG_OUTPUT_ROOT/$ARG_TARGET_FOLDER"
  TARGET_EVIDENCE_DIR="$TARGET_DIR/evidence"

  if [[ -e "$TARGET_DIR" ]]; then
    [[ "$ARG_REPLACE" == "1" ]] || error "Target folder already exists: $TARGET_DIR. Use --replace to overwrite it."
    info "Replacing existing target folder: $TARGET_DIR"
    safe_remove_target "$TARGET_DIR" "$ARG_OUTPUT_ROOT"
  fi

  mkdir -p "$TARGET_EVIDENCE_DIR"
}

copy_evidence_files() {
  local -a evidence_files
  evidence_files=()

  shopt -s nullglob
  evidence_files=("$ARG_EVIDENCE_DIR"/*)
  shopt -u nullglob

  if [[ "${#evidence_files[@]}" -eq 0 ]]; then
    warn "No evidence files found in $ARG_EVIDENCE_DIR"
    return 0
  fi

  cp -R "${evidence_files[@]}" "$TARGET_EVIDENCE_DIR/"
}

print_debug_trace() {
  debug "Evidence directory: $ARG_EVIDENCE_DIR"
  debug "Output root: $ARG_OUTPUT_ROOT"
  debug "Target folder: $ARG_TARGET_FOLDER"
  debug "Target directory: $TARGET_DIR"
}

# ============================================================================
# 6. REQUIRED ARGUMENTS CHECK
# ============================================================================

[[ -n "$ARG_EVIDENCE_DIR" ]] || error "Evidence directory is required. Use --evidence <dir>."
[[ -n "$ARG_TARGET_FOLDER" ]] || error "Target folder is required. Use --target <folder>."
[[ -n "$ARG_OUTPUT_ROOT" ]] || error "Output root is required. Use --output-root <dir>."
[[ "$ARG_TARGET_FOLDER" != */* ]] || error "Target folder must be a folder name, not a path."
[[ "$ARG_TARGET_FOLDER" != *\\* ]] || error "Target folder must be a folder name, not a path."

ARG_EVIDENCE_DIR="$(absolute_path "$ARG_EVIDENCE_DIR")"
ARG_OUTPUT_ROOT="$(absolute_path "$ARG_OUTPUT_ROOT")"

[[ -d "$ARG_EVIDENCE_DIR" ]] || error "Evidence directory does not exist: $ARG_EVIDENCE_DIR"
mkdir -p "$ARG_OUTPUT_ROOT"

# ============================================================================
# 7. DISPATCH
# ============================================================================

prepare_target_folder
copy_evidence_files
print_debug_trace

# ============================================================================
# 8. COMPLETED
# ============================================================================

echo ""
ok "Evidence files generated at $TARGET_DIR"
exit 0
