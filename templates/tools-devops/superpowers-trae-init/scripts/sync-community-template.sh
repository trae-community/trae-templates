#!/usr/bin/env bash
# Synchronize the distributable payload into a trae-templates checkout/bundle.
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: ./scripts/sync-community-template.sh TARGET

TARGET may be either:
  - a trae-templates repository root (contains templates/tools-devops), or
  - an empty/output directory that should receive the template itself.

The script refreshes the payload while preserving an existing bilingual
README.md and README.zh-CN.md. It excludes dependencies and local state.
EOF
}

if [[ $# -ne 1 || "$1" == "--help" || "$1" == "-h" ]]; then
  usage
  [[ $# -eq 1 ]] && exit 0 || exit 2
fi

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(cd "$script_dir/.." && pwd)"
target_input="$1"
mkdir -p "$target_input"
target_root="$(cd "$target_input" && pwd)"

if [[ -d "$target_root/templates/tools-devops" ]]; then
  template="$target_root/templates/tools-devops/superpowers-trae-init"
else
  template="$target_root"
fi

case "$template" in
  "$repo_root"|"$repo_root/"|"$repo_root/.trae"|"$repo_root/.trae/"*)
    echo "Refusing unsafe template target: $template" >&2
    exit 1
    ;;
esac

mkdir -p "$template/.trae" "$template/state" "$template/scripts"
rsync -a --delete \
  --exclude 'remembering-conversations/tool/node_modules/' \
  --exclude 'remembering-conversations/tool/dist/' \
  "$repo_root/.trae/" "$template/.trae/"
cp "$repo_root/state/core-memory-seed.md" "$template/state/"
cp "$repo_root/scripts/"*.sh "$template/scripts/"
cp "$repo_root/LICENSE" "$repo_root/NOTICE.md" "$repo_root/UPSTREAM.md" "$repo_root/.gitignore" "$template/"

printf 'Synchronized community template: %s\n' "$template"
printf 'Update/verify README.md and README.zh-CN.md before submitting.\n'
