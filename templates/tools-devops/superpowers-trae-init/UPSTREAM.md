# Upstream provenance and sync contract

本仓库不是凭空重写：迁移起点中的 skills 可逐文件追溯到上游仓库。发布时必须保留此记录、根目录 `LICENSE` 与 `NOTICE.md`。

## Imported snapshot

- Primary upstream project: [`obra/superpowers`](https://github.com/obra/superpowers)
- Historical skills repository: [`obra/superpowers-skills`](https://github.com/obra/superpowers-skills)（现已归档）
- Imported skills commit: [`cdcd624ad3fd8026deb692e565351854569798dd`](https://github.com/obra/superpowers-skills/commit/cdcd624ad3fd8026deb692e565351854569798dd)
- Commit date: `2025-10-14`
- Upstream license: MIT
- Original copyright: `Copyright (c) 2025 Jesse Vincent`

迁移起点最初落库的 commit 为 `ede02eca5b590cf7d15e021a470f37c322668369`（`feat: initialize TRAE superpowers migration`）。该历史用于解释来源，不表示当前仓库是上游官方版本。

## Mapping

上游采用分类目录，例如：

```text
skills/collaboration/brainstorming/
skills/debugging/systematic-debugging/
skills/problem-solving/when-stuck/
```

TRAE 模板将它们平铺为：

```text
.trae/skills/brainstorming/
.trae/skills/systematic-debugging/
.trae/skills/when-stuck/
```

除路径迁移外，起点中的 skill 文本和支持文件与上述历史快照一致；`skills/using-skills` 在 TRAE 下命名为 `.trae/skills/using-superpowers`。本地 `remembering-conversations/tool` 仍保留其历史 Claude Code 会话格式与 Anthropic SDK 边界，发布整理只修复测试隔离、类型检查、许可元数据、忽略规则和可执行位，不把它伪装成 TRAE 原生会话后端。

## TRAE-owned adaptation layer

以下内容属于本仓库的 TRAE 适配层，不应在同步上游时被机械覆盖：

- `.trae/rules/superpowers.md`
- `state/core-memory-seed.md`
- `scripts/`
- `community/`
- 根目录发布、安装和验证文档
- 平铺目录布局及 TRAE 原生 `Skill` / `Task` / `TodoWrite` / `manage_core_memory` 映射

## Reproducible provenance check

要验证未改动的历史 skill 文件是否仍与上游一致，可运行：

```bash
git clone https://github.com/obra/superpowers-skills.git /tmp/superpowers-skills
git -C /tmp/superpowers-skills checkout cdcd624ad3fd8026deb692e565351854569798dd

# 示例：应无差异
diff -u \
  /tmp/superpowers-skills/skills/collaboration/brainstorming/SKILL.md \
  .trae/skills/brainstorming/SKILL.md
```

本地 helper 的发布修复是明确例外，应通过 Git 历史审计，不要求与历史快照逐字节一致。

## Updating from upstream

`obra/superpowers` 此后已继续演进，因此升级不是简单覆盖：

1. 记录目标 `obra/superpowers` commit 和版本。
2. 在隔离分支中比较每个对应 skill 的完整目录。
3. 保留 TRAE 平铺布局、规则语义和原生工具映射。
4. 对新增/更改 skill 运行适用于 TRAE 的触发测试与仓库 `./scripts/verify.sh`。
5. 同步更新本文件、`NOTICE.md`、社区模板及变更说明。
6. 不恢复已归档仓库专用的自动拉取逻辑；把更新作为经过审查的迁移发布。
