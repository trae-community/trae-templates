#!/usr/bin/env bash
# Build a deterministic, dependency-free template directory from this repo.
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: ./scripts/package-template.sh [OUTPUT_DIR]

Default OUTPUT_DIR: dist/superpowers-trae-init
The generated template includes rules, skills, memory seed, attribution, and
installation documentation, but excludes node_modules and local state.
EOF
}

if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
  usage
  exit 0
fi

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(cd "$script_dir/.." && pwd)"
output="${1:-$repo_root/dist/superpowers-trae-init}"

if [[ "$output" != /* ]]; then
  output="$PWD/$output"
fi

case "$output" in
  "$repo_root"|"$repo_root/"|"$repo_root/.trae"|"$repo_root/.trae/"*)
    echo "Refusing unsafe output path inside source payload: $output" >&2
    exit 1
    ;;
esac

rm -rf "$output"
mkdir -p "$output/.trae" "$output/state" "$output/scripts"

rsync -a \
  --exclude 'remembering-conversations/tool/node_modules/' \
  --exclude 'remembering-conversations/tool/dist/' \
  "$repo_root/.trae/rules" "$repo_root/.trae/skills" "$output/.trae/"
cp "$repo_root/state/core-memory-seed.md" "$output/state/"
cp "$repo_root/scripts/"*.sh "$output/scripts/"

if [[ -f "$repo_root/README.zh-CN.md" ]]; then
  cp "$repo_root/README.md" "$repo_root/README.zh-CN.md" "$output/"
elif [[ -f "$repo_root/deliverables/trae-templates/templates/tools-devops/superpowers-trae-init/README.zh-CN.md" ]]; then
  cp "$repo_root/deliverables/trae-templates/templates/tools-devops/superpowers-trae-init/README.md" \
    "$repo_root/deliverables/trae-templates/templates/tools-devops/superpowers-trae-init/README.zh-CN.md" \
    "$output/"
else
  cp "$repo_root/README.md" "$output/"
fi
cp "$repo_root/NOTICE.md" "$repo_root/UPSTREAM.md" "$repo_root/LICENSE" "$repo_root/.gitignore" "$output/"

# Normalize executable bits needed by copied helpers.
while IFS= read -r -d '' file; do
  chmod +x "$file"
done < <(find "$output" -type f \( -name '*.sh' -o -name 'find-skills' -o -name 'skill-run' -o -name 'index-conversations' -o -name 'search-conversations' -o -name 'install-hook' -o -name 'sessionEnd' \) -print0)

printf 'Built template: %s\n' "$output"
printf 'Files: %s\n' "$(find "$output" -type f | wc -l | tr -d ' ')"
