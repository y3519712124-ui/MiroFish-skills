# MiroFish Skills

<p align="center">
  <img src="./mirofish/assets/readme-banner.png" alt="MiroFish Skills" width="100%" />
</p>

<p align="center">
  <strong>A portable MiroFish-style multi-agent prediction skill package</strong>
</p>

<p align="center">
  <em>Turn seed material into ontology, simulation planning, forecast reports, and agent interviews without requiring the original backend.</em>
</p>

<p align="center">
  <a href="./mirofish/SKILL.md"><img alt="Skill" src="https://img.shields.io/badge/skill-MiroFish-1489be"></a>
  <a href="./mirofish/agents/openai.yaml"><img alt="Codex" src="https://img.shields.io/badge/Codex-ready-3b82f6"></a>
  <a href="./mirofish/agents/claude-code.md"><img alt="Claude Code" src="https://img.shields.io/badge/Claude%20Code-supported-6b7280"></a>
  <a href="./mirofish/agents/openclaw.md"><img alt="OpenClaw" src="https://img.shields.io/badge/OpenClaw-supported-0ea5e9"></a>
  <a href="./mirofish/agents/hermes.md"><img alt="Hermes" src="https://img.shields.io/badge/Hermes-supported-22c55e"></a>
</p>

<p align="center">
  <a href="./README-ZH.md">Chinese README</a> | <a href="./mirofish/SKILL.md">Skill Entry</a> | <a href="./mirofish/references/worked-example.md">Worked Example</a>
</p>

## Overview

MiroFish Skills distills the operating pattern of [666ghj/MiroFish](https://github.com/666ghj/MiroFish) into a portable AI-agent skill. It is not a deployment guide for the original project and does not require the MiroFish backend. It teaches an agent how to reproduce the project's core reasoning pattern: build a structured scenario from seed material, turn it into an ontology, design a multi-agent simulation plan, generate a forecast report, and interrogate simulated agents for weak signals.

Use it when you want an AI agent to reason in the style of a parallel-world prediction engine:

```text
Seed material -> Ontology -> Simulation Plan -> Report -> Interviews
```

## Vision

MiroFish treats prediction as a world-building problem. A piece of news, a policy draft, a market signal, or a strategic scenario becomes the seed for a simulated social system. Actors receive incentives, memory, constraints, and relationships. The useful output is not a single guess, but a forecast chain: what changed, which branches failed, which signals matter, and what questions expose hidden assumptions.

This repository packages that behavior for agent ecosystems that can consume local instruction files.

## What This Skill Provides

- Scenario extraction from seed material
- Ontology and relationship design
- Offline simulation planning
- Agent profile and memory assumptions
- Forecast report structure
- Prediction-chain quality gates
- Interview prompts for simulated agents
- Optional runtime contracts for a live MiroFish-compatible backend
- Adapter notes for Codex, Claude Code, OpenClaw, and Hermes

## Quick Start

Copy or reference the `mirofish/` directory in your agent's skill system.

For Codex/OpenAI-compatible runners:

```text
Use the MiroFish skill from ./mirofish. Read SKILL.md first, then load references only when needed.
```

For Claude Code:

```text
Use the MiroFish skill in this folder. Read mirofish/SKILL.md first, then consult mirofish/agents/claude-code.md.
```

If a prompt asks for live backend behavior, treat it as an explicit advanced path; otherwise stay on the offline workflow.

For OpenClaw:

```text
Load the MiroFish skill from this folder. Follow mirofish/SKILL.md as the main instruction file.
```

For Hermes:

```text
Use this MiroFish skill package. Start with mirofish/SKILL.md and load only relevant references.
```

## Workflow

```mermaid
flowchart LR
  A["Seed material"] --> B["Scenario extraction"]
  B --> C["Ontology"]
  C --> D["Simulation plan"]
  D --> E["Agent incentives"]
  E --> F["Agent interactions"]
  F --> G["Forecast report"]
  G --> H["Agent interviews"]
  H --> I["Revised prediction chain"]
```

## Repository Layout

```text
.
|-- README.md
|-- README-ZH.md
|-- mirofish/
|   |-- SKILL.md
|   |-- agents/
|   |   |-- openai.yaml
|   |   |-- claude-code.md
|   |   |-- openclaw.md
|   |   `-- hermes.md
|   |-- assets/
|   |   |-- readme-banner.png
|   |   `-- github-social-preview.png
|   `-- references/
|       |-- api-surface.md
|       |-- execution-playbook.md
|       |-- offline-playbook.md
|       |-- output-patterns.md
|       |-- repo-map.md
|       |-- runtime-contract.md
|       |-- worked-example.md
|       `-- workflow-map.md
`-- make-banners.ps1
```

## Capability Modes

| Mode | Use When | Main Files |
| --- | --- | --- |
| Offline reasoning | You only need a prediction brief or simulation plan | `SKILL.md`, `offline-playbook.md`, `output-patterns.md` |
| Full workflow planning | You need ontology, report, and interview design without a backend | `SKILL.md`, `offline-playbook.md`, `worked-example.md` |
| Live backend execution | You have a MiroFish-compatible backend available | `runtime-contract.md`, `api-surface.md`, `execution-playbook.md` |
| Cross-agent packaging | You want to use the same skill in several agent runtimes | `agents/*`, `SKILL.md`, `references/*` |

## Relationship To MiroFish

This project is a skill distillation inspired by [666ghj/MiroFish](https://github.com/666ghj/MiroFish). It does not vendor the original source code and does not claim to replace the original system. For the full application, backend, frontend, and deployment instructions, use the upstream MiroFish repository.

## License

MIT. See [LICENSE](./LICENSE).
