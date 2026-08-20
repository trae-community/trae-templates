# Superpowers for TRAE 初始化模板

一份可复用的项目级模板，用于把适配后的 Superpowers 规则和 skills 接入 TRAE 工作流。

[English](./README.md)

> 这是非官方适配版本，不代表 `obra/superpowers` 或 TRAE 官方发布、背书。

## 包含内容

- `.trae/rules/superpowers.md`：启用 `alwaysApply`，保留迁移起点的铁律和 TRAE 工具映射。
- `.trae/skills/`：31 个平铺、可由 TRAE 发现的 skills。
- `state/core-memory-seed.md`：规范的 project 级记忆载荷，以及写入/回读提示。
- `scripts/`：安全安装、模板打包和可重复验证命令。
- `LICENSE`、`NOTICE.md`、`UPSTREAM.md`：上游 MIT 归属和精确导入快照。
- `remembering-conversations/tool` 下可选的本地 TypeScript/SQLite 会话辅助工具。

## 快速开始

在本模板目录中运行：

```bash
./scripts/install.sh /path/to/your/project
```

默认模式会保留已有文件和自定义 skill。只有明确希望覆盖同名文件时才使用：

```bash
./scripts/install.sh --force /path/to/your/project
```

也可以手动把 `.trae/rules` 和 `.trae/skills` 合并到目标项目的 `.trae/` 目录。

## 激活 project 级核心记忆

Git 模板无法直接修改 TRAE 运行时记忆。请在 **TRAE 中打开目标项目根目录**，复制 [`state/core-memory-seed.md`](./state/core-memory-seed.md) 中的 `Activation Prompt`，要求 Agent 使用 `manage_core_memory`。

验收必须同时满足：

- scope 为 `project`；
- 标题为 `Superpowers 严格工作流约束`；
- 关键词和完整内容与种子一致；
- 在新的 TRAE 会话中按同标题回读成功。

如果当前环境没有 `manage_core_memory`，应明确报告“尚未激活”，不能把种子文件当成运行时记忆证据。

## 构建与验证

```bash
npm ci --prefix .trae/skills/remembering-conversations/tool
./scripts/verify.sh
./scripts/build-release.sh v1.0.0 dist
```

发布命令会生成确定性的 `tar.gz` 和 `SHA256SUMS`。

该门禁检查目录结构、规则/skill 元数据、shell 语法、TypeScript 类型、21 个离线单元测试、依赖审计、干净打包、临时项目安装和 Git 卫生。

## 可选会话辅助工具

该工具保留了历史 Claude Code JSONL 输入格式和 Anthropic 摘要边界。TRAE 规则与 skills 不依赖它，它也不替代 `manage_core_memory`。本地归档和 SQLite 数据默认位于 `~/.config/superpowers/`，绝不能提交到仓库。

## 来源与归属

- 独立发布仓库：[`incactererande/superpowers-trae@v1.0.0`](https://github.com/incactererande/superpowers-trae/tree/v1.0.0)
- 主要上游：[`obra/superpowers`](https://github.com/obra/superpowers)
- 历史 skills 导入快照：[`obra/superpowers-skills@cdcd624`](https://github.com/obra/superpowers-skills/commit/cdcd624ad3fd8026deb692e565351854569798dd)
- 许可证：MIT；详见 [`LICENSE`](./LICENSE)、[`NOTICE.md`](./NOTICE.md) 和 [`UPSTREAM.md`](./UPSTREAM.md)。
