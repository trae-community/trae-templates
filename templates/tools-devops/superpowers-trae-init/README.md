# Superpowers for TRAE Init

A reusable project-local template that brings adapted Superpowers rules and skills into a TRAE workflow.

[中文说明](./README.zh-CN.md)

> This is an unofficial adaptation. It is not published or endorsed by `obra/superpowers` or TRAE.

## Included

- `.trae/rules/superpowers.md`: an `alwaysApply` workflow rule preserving the migrated iron laws and TRAE tool mapping.
- `.trae/skills/`: 31 flat, TRAE-discoverable skills.
- `state/core-memory-seed.md`: the canonical project-level memory payload plus write/read-back prompts.
- `scripts/`: safe install, package, and repeatable verification commands.
- `LICENSE`, `NOTICE.md`, and `UPSTREAM.md`: upstream MIT attribution and the exact imported snapshot.
- An optional local TypeScript/SQLite conversation helper under `remembering-conversations/tool`.

## Quick start

From this template directory:

```bash
./scripts/install.sh /path/to/your/project
```

The default mode preserves existing files and custom skills. Use `--force` only when you intentionally want this template to replace same-name files:

```bash
./scripts/install.sh --force /path/to/your/project
```

You may also manually merge `.trae/rules` and `.trae/skills` into the target project's `.trae/` directory.

## Activate project memory

A Git template cannot directly mutate TRAE runtime memory. Open the **target project root in TRAE**, copy the `Activation Prompt` from [`state/core-memory-seed.md`](./state/core-memory-seed.md), and ask the Agent to use `manage_core_memory`.

Acceptance requires all of the following:

- scope is `project`;
- title is `Superpowers 严格工作流约束`;
- keywords and full content match the seed;
- a same-title read-back succeeds in a fresh TRAE session.

If `manage_core_memory` is unavailable, report the memory as not activated. Do not treat the seed file as runtime-memory evidence.

## Build and verify

```bash
npm ci --prefix .trae/skills/remembering-conversations/tool
./scripts/verify.sh
./scripts/build-release.sh v1.0.0 dist
```

The release command produces a deterministic `tar.gz` and `SHA256SUMS`.

The gate checks structure, rule/skill metadata, shell syntax, TypeScript types, 21 offline unit tests, dependency audit, clean packaging, smoke installation, and Git hygiene.

## Optional conversation helper

The helper retains its historical Claude Code JSONL input format and Anthropic summarization boundary. It is not required for TRAE rules or skills, and it does not replace `manage_core_memory`. Local archives and SQLite data stay under `~/.config/superpowers/` and must never be committed.

## Source and attribution

- Standalone release: [`incactererande/superpowers-trae@v1.0.0`](https://github.com/incactererande/superpowers-trae/tree/v1.0.0)
- Primary upstream: [`obra/superpowers`](https://github.com/obra/superpowers)
- Historical imported skills snapshot: [`obra/superpowers-skills@cdcd624`](https://github.com/obra/superpowers-skills/commit/cdcd624ad3fd8026deb692e565351854569798dd)
- License: MIT; see [`LICENSE`](./LICENSE), [`NOTICE.md`](./NOTICE.md), and [`UPSTREAM.md`](./UPSTREAM.md).
