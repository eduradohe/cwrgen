#!/usr/bin/env bash
# cw.sh - Generate Creative Work evidence for one Git repository.
#
# Usage:
#   cw.sh --repo <path> --target <dir> --prefix <name> [options]
#
# Examples:
#   cw.sh --repo ~/workspace/service --target ~/workspace/evidence --prefix service
#   cw.sh --author user@example.com --start-date 2026-04-01 --repo . --target ./evidence --prefix current

set -euo pipefail

# ============================================================================
# 1. CONSTANTS
# ============================================================================

readonly SCRIPT_NAME="$(basename "$0")"
readonly DEFAULT_UNIFIED_LINES="9999999"

# ============================================================================
# 2. HELPER FUNCTIONS
# ============================================================================

usage() {
  cat <<'USAGE'
Generate Creative Work evidence for one Git repository.

Usage:
  cw.sh --repo <path> --target <dir> --prefix <name> [options]

Options:
  -a, --author <email>       Git committer email to include.
  -s, --start-date <date>    Start date for commits, for example 2026-04-01.
  -t, --target <dir>         Directory where evidence files are written.
  -r, --repo <path>          Repository directory.
  -p, --prefix <name>        Evidence filename prefix.
  -D, --debug [value]        Enable debug output. Optional value is accepted for compatibility.
  -h, --help                 Show this help.

Outputs:
  <target>/<prefix>-evidence.diff
  <target>/<prefix>-evidence.tar.gz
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

require_command() {
  local command_name="$1"
  command -v "$command_name" >/dev/null 2>&1 || error "Required command not found: $command_name"
}

is_git_repository() {
  local repo_dir="$1"
  git -C "$repo_dir" rev-parse --is-inside-work-tree >/dev/null 2>&1
}

require_value() {
  local option_name="$1"
  local option_value="${2:-}"

  [[ -n "$option_value" ]] || error "Option $option_name requires a value"
  [[ "$option_value" != -* ]] || error "Option $option_name requires a value"
}

absolute_path() {
  local input_path="$1"

  case "$input_path" in
    /* | [A-Za-z]:/* | [A-Za-z]:\\* | //*)
      printf '%s\n' "$input_path"
      ;;
    *)
      printf '%s/%s\n' "$PWD" "$input_path"
      ;;
  esac
}

make_temp_file() {
  mktemp "${TMPDIR:-/tmp}/cwgen.XXXXXX"
}

cleanup() {
  [[ -z "$TMP_CHANGED_FILES" || ! -f "$TMP_CHANGED_FILES" ]] || rm -f "$TMP_CHANGED_FILES"
  [[ -z "$TMP_EXISTING_FILES" || ! -f "$TMP_EXISTING_FILES" ]] || rm -f "$TMP_EXISTING_FILES"
}

# ============================================================================
# 3. VARIABLES FOR COMMAND INPUT
# ============================================================================

ARG_AUTHOR="$(git config user.email 2>/dev/null || true)"
ARG_START_DATE=""
ARG_TARGET_DIR=""
ARG_REPO_DIR=""
ARG_PREFIX=""
ARG_DEBUG="0"

TMP_CHANGED_FILES=""
TMP_EXISTING_FILES=""

# ============================================================================
# 4. INPUT PARSING LOOP
# ============================================================================

while [[ $# -gt 0 ]]; do
  case "$1" in
    --author | -a)
      require_value "$1" "${2:-}"
      ARG_AUTHOR="$2"
      shift 2
      ;;
    --start-date | -s)
      require_value "$1" "${2:-}"
      ARG_START_DATE="$2"
      shift 2
      ;;
    --target | -t)
      require_value "$1" "${2:-}"
      ARG_TARGET_DIR="$2"
      shift 2
      ;;
    --repo | -r)
      require_value "$1" "${2:-}"
      ARG_REPO_DIR="$2"
      shift 2
      ;;
    --prefix | -p)
      require_value "$1" "${2:-}"
      ARG_PREFIX="$2"
      shift 2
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

generate_diff_evidence() {
  local diff_file="$ARG_TARGET_DIR/$ARG_PREFIX-evidence.diff"

  info "Generating diff evidence for $ARG_PREFIX"
  git -C "$ARG_REPO_DIR" log \
    --committer="$ARG_AUTHOR" \
    --pretty=fuller \
    --no-merges \
    --since="$ARG_START_DATE 00:00:00" \
    --all \
    -p \
    --unified="$DEFAULT_UNIFIED_LINES" \
    >"$diff_file"
}

collect_changed_files() {
  TMP_CHANGED_FILES="$(make_temp_file)"
  TMP_EXISTING_FILES="$(make_temp_file)"

  git -C "$ARG_REPO_DIR" log \
    --committer="$ARG_AUTHOR" \
    --no-merges \
    --since="$ARG_START_DATE 00:00:00" \
    --all \
    --name-only \
    --pretty=format: \
    | awk 'NF && !seen[$0]++ { print }' \
    >"$TMP_CHANGED_FILES"

  while IFS= read -r relative_path || [[ -n "$relative_path" ]]; do
    [[ -n "$relative_path" ]] || continue

    if git -C "$ARG_REPO_DIR" ls-files --error-unmatch -- "$relative_path" >/dev/null 2>&1 \
      && [[ -f "$ARG_REPO_DIR/$relative_path" ]]; then
      printf '%s\n' "$relative_path" >>"$TMP_EXISTING_FILES"
    fi
  done <"$TMP_CHANGED_FILES"
}

generate_archive_evidence() {
  local archive_file="$ARG_TARGET_DIR/$ARG_PREFIX-evidence.tar.gz"

  info "Generating archive evidence for $ARG_PREFIX"
  collect_changed_files

  (
    cd "$ARG_REPO_DIR"
    tar -czf "$archive_file" -T "$TMP_EXISTING_FILES"
  )
}

print_debug_trace() {
  debug "Repository: $ARG_REPO_DIR"
  debug "Target: $ARG_TARGET_DIR"
  debug "Prefix: $ARG_PREFIX"
  debug "Author: $ARG_AUTHOR"
  debug "Start date: $ARG_START_DATE"
}

# ============================================================================
# 6. REQUIRED ARGUMENTS CHECK
# ============================================================================

trap cleanup EXIT

require_command git
require_command tar
require_command awk
require_command mktemp

[[ -n "$ARG_AUTHOR" ]] || error "Author is required. Use --author or configure git user.email."
[[ -n "$ARG_START_DATE" ]] || error "Start date is required. Use --start-date YYYY-MM-DD."
[[ -n "$ARG_TARGET_DIR" ]] || error "Target directory is required. Use --target <dir>."
[[ -n "$ARG_REPO_DIR" ]] || error "Repository directory is required. Use --repo <path>."
[[ -n "$ARG_PREFIX" ]] || error "Prefix is required. Use --prefix <name>."
[[ "$ARG_START_DATE" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] || error "Start date must use YYYY-MM-DD format."

ARG_REPO_DIR="$(absolute_path "$ARG_REPO_DIR")"
ARG_TARGET_DIR="$(absolute_path "$ARG_TARGET_DIR")"

is_git_repository "$ARG_REPO_DIR" || error "Not a Git repository: $ARG_REPO_DIR"
mkdir -p "$ARG_TARGET_DIR"

# ============================================================================
# 7. DISPATCH
# ============================================================================

generate_diff_evidence
generate_archive_evidence
print_debug_trace

# ============================================================================
# 8. COMPLETED
# ============================================================================

echo ""
ok "Completed."
exit 0
