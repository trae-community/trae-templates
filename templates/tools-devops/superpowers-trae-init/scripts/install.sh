#!/usr/bin/env bash
# Install the repository's project-local TRAE payload into another project.
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: ./scripts/install.sh [--force] [TARGET_PROJECT]

Copies .trae/rules and .trae/skills into TARGET_PROJECT/.trae.
Existing files are preserved unless --force is supplied. The script never
writes TRAE core memory; activate state/core-memory-seed.md inside TRAE.

Examples:
  ./scripts/install.sh ../my-project
  ./scripts/install.sh --force ../my-project
EOF
}

force=0
target=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --force)
      force=1
      shift
      ;;
    --help|-h)
      usage
      exit 0
      ;;
    --*)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 2
      ;;
    *)
      if [[ -n "$target" ]]; then
        echo "Only one target project may be supplied." >&2
        exit 2
      fi
      target="$1"
      shift
      ;;
  esac
done

target="${target:-.}"
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(cd "$script_dir/.." && pwd)"
source_trae="$repo_root/.trae"

if [[ ! -d "$target" ]]; then
  echo "Target project does not exist: $target" >&2
  exit 1
fi

target_root="$(cd "$target" && pwd)"
target_trae="$target_root/.trae"

if [[ "$target_trae" == "$source_trae" ]]; then
  echo "Source and target are the same; nothing to install."
  exit 0
fi

mkdir -p "$target_trae/rules" "$target_trae/skills"

rsync_args=(-a)
if [[ "$force" -eq 0 ]]; then
  rsync_args+=(--ignore-existing)
fi

rsync "${rsync_args[@]}" "$source_trae/rules/" "$target_trae/rules/"
rsync "${rsync_args[@]}" \
  --exclude 'remembering-conversations/tool/node_modules/' \
  --exclude 'remembering-conversations/tool/dist/' \
  "$source_trae/skills/" "$target_trae/skills/"

cat <<EOF
Installed Superpowers for TRAE:
  source: $source_trae
  target: $target_trae
  mode:   $([[ "$force" -eq 1 ]] && echo overwrite || echo preserve-existing)

Next: open $target_root in TRAE and activate the project memory from:
  $repo_root/state/core-memory-seed.md
EOF
