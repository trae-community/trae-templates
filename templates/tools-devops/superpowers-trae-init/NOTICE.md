# Notice

Superpowers for TRAE 包含从 Superpowers 项目迁移、筛选、平铺和适配的内容。

## Upstream attribution

- Primary upstream project: `obra/superpowers`
- Primary upstream repository: `https://github.com/obra/superpowers`
- Historical imported skills repository: `https://github.com/obra/superpowers-skills`
- Imported skills snapshot: `cdcd624ad3fd8026deb692e565351854569798dd` (2025-10-14)
- Upstream license: MIT
- Original copyright notice: `Copyright (c) 2025 Jesse Vincent`

精确目录映射、迁移起点和同步约定见 [UPSTREAM.md](./UPSTREAM.md)。

## This repository

- `.trae/skills/` 保留迁移内容的上游方法、技能文本与支持文件，并调整为 TRAE 项目级平铺布局。
- `.trae/rules/superpowers.md`、核心记忆种子、安装/打包/验证脚本和发布文档属于 TRAE 适配层。
- `remembering-conversations/tool` 源自历史 skills 快照；其中第三方依赖受各自许可证约束，依赖不随 Git 仓库提交，使用者通过 `npm ci` 安装。
- 本仓库不是 `obra/superpowers`、`obra/superpowers-skills` 或 TRAE 的官方仓库，与这些项目不存在官方从属、合作背书或品牌代表关系。

## License handling

- 上游 MIT 许可文本和版权声明保留在 [LICENSE](./LICENSE)。
- 本仓库新增的整理、适配、脚本与模板化内容按 MIT License 提供。
- 任何 substantial portions 的复制或再分发都应保留 `LICENSE`、本 Notice 和相应上游链接。
