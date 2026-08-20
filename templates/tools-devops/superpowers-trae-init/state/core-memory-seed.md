# TRAE Project Core Memory Seed

> 这是可复制的初始化载荷，不是 TRAE 核心记忆数据库本身。核心记忆由 TRAE 运行时维护，仓库不能用普通文件或脚本伪造工具写入结果。

## Metadata

- **Scope:** `project`
- **Title:** `Superpowers 严格工作流约束`
- **Keywords:** `superpowers|workflow|tdd|debugging|skills`

## Content

本项目严格遵循 obra/superpowers 敏捷开发方法论。

1. 绝对禁令：严禁未经设计直接写代码，必须严格执行 brainstorming -> using-git-worktrees -> writing-plans -> test-driven-development -> code-review -> finish-branch 的生命周期闭环。
2. 调试红线：Debug 时绝对禁止猜测，遇到报错必须强制调用 systematic-debugging 技能进行四阶段根因排查。
3. 技能触发：所有的技能调用必须通过内置的 Skill 工具（如 Skill(name="brainstorming")）真实执行，严禁仅在对话中口头敷衍或解释。
4. 认知破局：遇到架构冲突、无法定位的死 Bug 或解题卡壳，必须主动使用 problem-solving 类技能（如 when-stuck）来打破僵局。

## Activation Prompt

在 **TRAE 中打开目标项目根目录**，新建会话并发送以下内容：

```text
请使用 manage_core_memory 工具，在 project 级别添加或更新一条核心记忆，并在写入后按标题回读确认。

标题：Superpowers 严格工作流约束
关键词：superpowers|workflow|tdd|debugging|skills
内容：
本项目严格遵循 obra/superpowers 敏捷开发方法论。

1. 绝对禁令：严禁未经设计直接写代码，必须严格执行 brainstorming -> using-git-worktrees -> writing-plans -> test-driven-development -> code-review -> finish-branch 的生命周期闭环。
2. 调试红线：Debug 时绝对禁止猜测，遇到报错必须强制调用 systematic-debugging 技能进行四阶段根因排查。
3. 技能触发：所有的技能调用必须通过内置的 Skill 工具（如 Skill(name="brainstorming")）真实执行，严禁仅在对话中口头敷衍或解释。
4. 认知破局：遇到架构冲突、无法定位的死 Bug 或解题卡壳，必须主动使用 problem-solving 类技能（如 when-stuck）来打破僵局。

完成条件：工具返回成功；回读结果的 scope 为 project；标题、关键词和内容与上面一致。若当前运行环境没有 manage_core_memory，请明确报告未激活，不要用仓库文件冒充核心记忆。
```

## Read-back Check

另开一个 TRAE 会话，发送：

```text
请读取当前项目的 project 级核心记忆，并只返回标题为“Superpowers 严格工作流约束”的条目及其 scope、关键词和完整内容；不要创建或修改记忆。
```

只有回读得到同标题、`project` scope 和完整内容，才算运行时初始化完成。删除或重新克隆仓库后仍应由 TRAE 的项目记忆界面/工具确认，而不是以本文件是否存在为准。
