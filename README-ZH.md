# MiroFish Skills 中文说明

MiroFish Skills 是一个受 [666ghj/MiroFish](https://github.com/666ghj/MiroFish) 启发的可移植 AI Agent 技能包。

它不是原项目的部署说明，也不要求运行 MiroFish 后端。它把 MiroFish 的核心推演方式蒸馏成一套可被 Codex、Claude Code、OpenClaw、Hermes 等 Agent 读取和执行的本地技能。

```text
种子信息 -> 本体/关系 -> 模拟计划 -> 推演报告 -> 智能体访谈
```

## 它能做什么

- 从新闻、政策草案、金融信号或场景材料中抽取关键实体
- 构建可推演的本体和关系图
- 设计多智能体社会模拟计划
- 输出未来轨迹、分支路径、弱信号和不确定性
- 生成智能体访谈问题，用来检验推演链

## 默认不需要后端

默认使用离线推演路径：

```text
mirofish/SKILL.md
mirofish/references/offline-playbook.md
mirofish/references/worked-example.md
```

只有当你明确要连接原 MiroFish 后端时，才需要参考：

```text
mirofish/references/runtime-contract.md
mirofish/references/api-surface.md
mirofish/references/execution-playbook.md
```

## 给不同 Agent 使用

Codex / OpenAI 兼容入口：

```text
mirofish/agents/openai.yaml
```

Claude Code：

```text
mirofish/agents/claude-code.md
```

OpenClaw：

```text
mirofish/agents/openclaw.md
```

Hermes：

```text
mirofish/agents/hermes.md
```

## 与 MiroFish 的关系

本仓库是社区衍生的 Skill distillation，不包含上游 MiroFish 源码，也不声称替代原系统。

如果你要运行完整应用、前端、后端或官方项目，请使用上游仓库：[666ghj/MiroFish](https://github.com/666ghj/MiroFish)。
