#!/usr/bin/env bash
# Build a deterministic template archive and SHA-256 checksum.
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: ./scripts/build-release.sh [VERSION] [OUTPUT_DIR]

Defaults:
  VERSION:    v1.0.0
  OUTPUT_DIR: dist

Creates:
  superpowers-trae-init-VERSION.tar.gz
  SHA256SUMS
EOF
}

if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
  usage
  exit 0
fi

version="${1:-v1.0.0}"
output="${2:-dist}"
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(cd "$script_dir/.." && pwd)"

if [[ "$output" != /* ]]; then
  output="$repo_root/$output"
fi

case "$output" in
  "$repo_root"|"$repo_root/"|"$repo_root/.trae"|"$repo_root/.trae/"*)
    echo "Refusing unsafe release output: $output" >&2
    exit 1
    ;;
esac

stage="$(mktemp -d)"
trap 'rm -rf "$stage"' EXIT
"$script_dir/package-template.sh" "$stage/superpowers-trae-init" >/dev/null

mkdir -p "$output"
archive="superpowers-trae-init-${version}.tar.gz"
tar --sort=name \
  --mtime='UTC 1970-01-01' \
  --owner=0 --group=0 --numeric-owner \
  -cf - -C "$stage" superpowers-trae-init \
  | gzip -n > "$output/$archive"

(
  cd "$output"
  sha256sum "$archive" > SHA256SUMS
)

printf 'Built release archive: %s\n' "$output/$archive"
printf 'Checksum: '
cat "$output/SHA256SUMS"
