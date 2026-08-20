#!/usr/bin/env bash
# Repeatable release verification for Superpowers for TRAE.
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(cd "$script_dir/.." && pwd)"
cd "$repo_root"

fail() {
  echo "ERROR: $*" >&2
  exit 1
}

require_file() {
  [[ -f "$1" ]] || fail "missing file: $1"
}

require_dir() {
  [[ -d "$1" ]] || fail "missing directory: $1"
}

echo '== Structure =='
for file in README.md LICENSE NOTICE.md .gitignore state/core-memory-seed.md .trae/rules/superpowers.md; do
  require_file "$file"
done
for dir in .trae/skills scripts; do
  require_dir "$dir"
done

skill_count=0
while IFS= read -r skill_file; do
  skill_count=$((skill_count + 1))
  grep -q '^---$' "$skill_file" || fail "missing frontmatter delimiter: $skill_file"
  grep -q '^name:' "$skill_file" || fail "missing name: $skill_file"
  grep -q '^description:' "$skill_file" || fail "missing description: $skill_file"
  grep -q '^when_to_use:' "$skill_file" || fail "missing when_to_use: $skill_file"
done < <(find .trae/skills -mindepth 2 -maxdepth 2 -name SKILL.md -type f | sort)
[[ "$skill_count" -ge 1 ]] || fail 'no skills found'
echo "Skills: $skill_count"

grep -q '^alwaysApply: true$' .trae/rules/superpowers.md || fail 'superpowers rule is not alwaysApply'
grep -q 'Scope.*`project`' state/core-memory-seed.md || fail 'memory seed does not declare project scope'
grep -q 'Superpowers 严格工作流约束' state/core-memory-seed.md || fail 'memory seed title missing'
grep -q 'Copyright (c) 2025 Jesse Vincent' LICENSE || fail 'upstream copyright missing'
grep -q 'obra/superpowers' NOTICE.md || fail 'upstream attribution missing'

if [[ -d .git ]]; then
  if git ls-files | grep -E '(^|/)node_modules/' >/dev/null; then
    fail 'git tracks node_modules content'
  fi
  if git ls-files | grep -E '\.(sqlite|db)(-|$)' >/dev/null; then
    fail 'git tracks local database content'
  fi
fi

echo '== Shell syntax =='
while IFS= read -r -d '' file; do
  bash -n "$file"
done < <(find scripts .trae/skills -path '*/node_modules' -prune -o -type f \( -name '*.sh' -o -name 'find-skills' -o -name 'skill-run' -o -name 'index-conversations' -o -name 'search-conversations' -o -name 'install-hook' -o -name 'sessionEnd' \) -print0)

echo '== Conversation helper =='
npm --prefix .trae/skills/remembering-conversations/tool run verify
npm --prefix .trae/skills/remembering-conversations/tool audit --audit-level=high

echo '== Package and smoke-install =='
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
./scripts/package-template.sh "$tmp/package"
require_file "$tmp/package/README.md"
require_file "$tmp/package/README.zh-CN.md"
require_file "$tmp/package/UPSTREAM.md"
mkdir -p "$tmp/target/.trae/rules" "$tmp/target/.trae/skills/custom"
printf '%s\n' 'keep this custom rule' > "$tmp/target/.trae/rules/custom.md"
printf '%s\n' 'keep this custom skill' > "$tmp/target/.trae/skills/custom/SKILL.md"
"$tmp/package/scripts/install.sh" "$tmp/target" >/dev/null
require_file "$tmp/target/.trae/rules/superpowers.md"
require_file "$tmp/target/.trae/skills/brainstorming/SKILL.md"
grep -q 'keep this custom rule' "$tmp/target/.trae/rules/custom.md" || fail 'installer removed a custom rule'
grep -q 'keep this custom skill' "$tmp/target/.trae/skills/custom/SKILL.md" || fail 'installer removed a custom skill'
if find "$tmp/package" -path '*/node_modules/*' -print -quit | grep -q .; then
  fail 'package contains node_modules'
fi

./scripts/build-release.sh test "$tmp/release-a" >/dev/null
./scripts/build-release.sh test "$tmp/release-b" >/dev/null
cmp -s "$tmp/release-a/superpowers-trae-init-test.tar.gz" "$tmp/release-b/superpowers-trae-init-test.tar.gz" || fail 'release archives are not deterministic'
cmp -s "$tmp/release-a/SHA256SUMS" "$tmp/release-b/SHA256SUMS" || fail 'release checksums are not deterministic'
(cd "$tmp/release-a" && sha256sum -c SHA256SUMS >/dev/null) || fail 'release checksum verification failed'
tar -tzf "$tmp/release-a/superpowers-trae-init-test.tar.gz" > "$tmp/release-files.txt"
if grep -q '/node_modules/' "$tmp/release-files.txt"; then
  fail 'release archive contains node_modules'
fi

mkdir -p "$tmp/community/templates/tools-devops/superpowers-trae-init"
printf '%s\n' 'preserve bilingual docs' > "$tmp/community/templates/tools-devops/superpowers-trae-init/README.md"
printf '%s\n' '保留双语文档' > "$tmp/community/templates/tools-devops/superpowers-trae-init/README.zh-CN.md"
./scripts/sync-community-template.sh "$tmp/community" >/dev/null
require_file "$tmp/community/templates/tools-devops/superpowers-trae-init/.trae/rules/superpowers.md"
grep -q 'preserve bilingual docs' "$tmp/community/templates/tools-devops/superpowers-trae-init/README.md" || fail 'community sync replaced README.md'
grep -q '保留双语文档' "$tmp/community/templates/tools-devops/superpowers-trae-init/README.zh-CN.md" || fail 'community sync replaced README.zh-CN.md'

bundle="deliverables/trae-templates/templates/tools-devops/superpowers-trae-init"
if [[ -d "$bundle" ]]; then
  echo '== Community delivery bundle =='
  require_file "$bundle/README.md"
  require_file "$bundle/README.zh-CN.md"
  diff -qr --exclude=node_modules --exclude=dist .trae "$bundle/.trae" >/dev/null || fail 'community bundle .trae payload is out of sync'
  diff -qr scripts "$bundle/scripts" >/dev/null || fail 'community bundle scripts are out of sync'
  for file in LICENSE NOTICE.md UPSTREAM.md .gitignore; do
    cmp -s "$file" "$bundle/$file" || fail "community bundle differs: $file"
  done
  git apply --numstat deliverables/trae-templates/README.md.patch >/dev/null || fail 'invalid README.md.patch'
  git apply --numstat deliverables/trae-templates/README.zh-CN.md.patch >/dev/null || fail 'invalid README.zh-CN.md.patch'
fi

echo '== Git hygiene =='
if [[ -d .git ]]; then
  if git ls-files | grep -E '(^|/)node_modules/|\.(sqlite|db)(-|$)' >/dev/null; then
    fail 'git tracks generated dependencies or databases'
  fi
  git diff --check
else
  echo 'No .git directory yet; tracked-file checks will run after initialization.'
fi

echo 'Verification passed.'
