# MiroFish Skills - Chinese README

> Encoding note: this file is intentionally kept ASCII-safe in the first public commit to avoid Windows console encoding damage. The main README links here as the Chinese entry point; the full Chinese copy can be added from the GitHub web editor or any UTF-8-safe editor.

## Summary

MiroFish Skills is a portable skill package inspired by [666ghj/MiroFish](https://github.com/666ghj/MiroFish). It distills the original project's core capability pattern into agent instructions:

```text
Seed material -> Ontology -> Graph -> Simulation -> Report -> Interviews
```

It is designed for Codex, Claude Code, OpenClaw, Hermes, and other agents that can consume local instruction files.

## How To Use

Use the `mirofish/` folder as the skill package.

Primary entry:

```text
mirofish/SKILL.md
```

Agent adapters:

```text
mirofish/agents/openai.yaml
mirofish/agents/claude-code.md
mirofish/agents/openclaw.md
mirofish/agents/hermes.md
```

Reference files:

```text
mirofish/references/
```

## Relationship To MiroFish

This repository is a skill distillation inspired by MiroFish. It does not include the upstream MiroFish source code and does not replace the original application. For the full application, use the upstream repository.
