---
name: mirofish
description: Build and run MiroFish-style multi-agent prediction workflows: extract seed structure, design an ontology, set up a social simulation, generate a forecast report, and interrogate the simulated world. Use when the user wants to turn news, policy drafts, financial signals, or story material into a parallel-world simulation, prediction brief, or agent interview workflow.
---

# MiroFish

## Overview

Use this skill to turn seed material into a MiroFish-style prediction workflow: extract the scenario structure, design a workable ontology, prepare a graph-backed simulation, generate a forecast report, and interrogate the simulated agents.

## Operating Rule

Do not treat MiroFish as a generic summary tool. Treat it as a prediction workflow:
seed material -> structure -> ontology -> graph -> simulation -> report -> interviews.

## 1. Extract the Scenario

From the user's seed material, identify:

- core entities: people, organizations, events, policies, places, assets
- relationship types: support, conflict, dependency, cause, influence, transfer, response
- timeline anchors: already happened, pending, hypothetical, deadline-bound
- explicit constraints: what must happen, what must not happen, what time horizon matters

Keep only entities and relations that can change the outcome.

Prefer relations that affect behavior or decision-making, such as:

- `supports`
- `opposes`
- `depends_on`
- `causes`
- `blocks`
- `influences`
- `allocates`

Avoid relations that do not help prediction, such as purely spatial or decorative links.

## 1.5 Identify Inference Targets

Before designing the ontology, mark:

- decision points: moments where actors choose between distinct paths
- constraint violations: events that would invalidate the forecast
- observable signals: facts that would confirm or refute each branch
- branch drivers: the few variables that can actually flip the outcome

If no clear decision points exist, ask the user for more context or narrow the scenario.

## 2. Design the Ontology

Turn the scenario into a compact ontology.

For each entity type, define:

- what it represents
- what distinguishes it from similar entities
- what evidence in the seed material supports it
- what it can do inside the simulation

For each relation type, define:

- direction
- meaning
- whether it is observable, inferred, or hypothetical
- whether it should affect simulation behavior

## Ontology Quality Check

Require the ontology to pass these checks before moving on:

- every major actor in the seed material has a place in the schema
- relation types are specific enough to guide simulation behavior
- conflicting labels or duplicate concepts are merged
- the ontology is small enough to simulate, not an exhaustive taxonomy

If the ontology is too vague or too broad, refine it before continuing.

## 3. Design the Simulation

Choose simulation parameters from the user's intent:

- agent scale: enough to cover the main viewpoints, not a fake population census
- interaction channels: only the channels needed for the scenario
- memory scope: seed facts, important context, and the few signals that drive divergence
- round structure: enough rounds to expose convergence, conflict, or branching
- stop condition: target date, stable convergence, or clear fracture

Design for tension, not just crowd size. Include agents that:

- hold conflicting incentives
- control scarce information or resources
- represent institutions, not only individuals
- can plausibly shift the trajectory

## Simulation Quality Check

Require the simulation design to answer:

- what specific outcome is being forecast?
- which agents have conflicting incentives on that outcome?
- which 2-3 signals would flip the result if they changed?
- how do you detect stable convergence or irreversible split?
- what would make this scenario unsuitable for MiroFish?

If the design cannot answer these, refine the agents, add missing constraint entities, or ask for missing assumptions.

## 4. Generate the Report

The report should include:

- the forecast target
- the scenario summary
- the key entities and relationships
- the most likely trajectory
- meaningful alternative branches
- confidence and caveats
- what evidence supports each claim

Separate observed facts from inferred branches.

## 4.5 Extract the Prediction Chain

From the simulation output, trace:

1. which agent actions moved the outcome
2. which constraints blocked alternative branches
3. which assumptions, if wrong, would reverse the forecast

The report must expose this chain, not just summarize the most common trajectory.

## 5. Interrogate the Simulated World

After the report, use interviews to test the forecast.

Ask questions that expose:

- motives
- constraints
- alliances
- likely reactions to shocks
- where public statements diverge from private incentives

Use interviews to test weak links in the forecast chain:

- ask counterfactuals
- ask for hidden constraints
- ask how a key shock would change behavior
- compare stated intent with simulated action

When answers conflict, treat that as a signal, not noise.

## Interview Quality Check

A good interview round:

- targets the agents most relevant to the forecast
- asks follow-ups that test weak links in the reasoning chain
- stops when the answers either confirm the causal chain or expose a contradiction worth revising
- marks unsupported claims as uncertain instead of smoothing them over
- ignores generic responses that do not change the forecast

## Execution Playbook

Use this sequence when you need to actually drive the workflow:

1. Upload seed material and generate the ontology.
2. Build the graph from the ontology and extracted text.
3. Create the simulation from the project and graph.
4. Prepare agent profiles and simulation config.
5. Start the simulation.
6. Generate the report and wait for completion.
7. Interview the simulated agents or the report agent.

Before making requests, read [references/runtime-contract.md](references/runtime-contract.md) for base URL, backend configuration, polling intervals, timeout limits, response field checks, and recovery rules.

## Endpoint Selection

- Use `POST /api/graph/ontology/generate` for the first conversion from raw documents to ontology.
- Use `POST /api/graph/build` after ontology generation to create the graph.
- Use `POST /api/simulation/create` to bind a project to a simulation.
- Use `POST /api/simulation/prepare` to generate profiles and simulation config.
- Use `POST /api/simulation/start` to launch the agent runtime.
- Use `POST /api/report/generate` after the simulation is running or ready.
- Use `POST /api/simulation/interview` or batch variants after the report exists.

## Async Polling

Poll these until they finish:

- graph build: `GET /api/graph/task/<task_id>`
- simulation preparation: `GET /api/simulation/prepare/status`
- report generation: `POST /api/report/generate/status`

Stop polling when the status becomes a completed or failed state. If a task fails, inspect the returned message before retrying.

## Minimal Payload Shapes

### Ontology generation

```json
{
  "simulation_requirement": "Predict ...",
  "project_name": "Scenario name",
  "additional_context": "Optional context"
}
```

### Graph build

```json
{
  "project_id": "proj_xxxx",
  "graph_name": "Scenario graph",
  "chunk_size": 500,
  "chunk_overlap": 50
}
```

### Simulation create

```json
{
  "project_id": "proj_xxxx",
  "graph_id": "mirofish_xxxx",
  "enable_twitter": true,
  "enable_reddit": true
}
```

### Simulation prepare

```json
{
  "simulation_id": "sim_xxxx",
  "entity_types": ["PublicFigure", "Organization"],
  "use_llm_for_profiles": true,
  "parallel_profile_count": 5,
  "force_regenerate": false
}
```

### Simulation start

```json
{
  "simulation_id": "sim_xxxx",
  "platform": "parallel",
  "max_rounds": 100,
  "enable_graph_memory_update": false,
  "force": false
}
```

### Report generate

```json
{
  "simulation_id": "sim_xxxx",
  "force_regenerate": false
}
```

### Interview

```json
{
  "simulation_id": "sim_xxxx",
  "agent_id": 0,
  "prompt": "What would change your position?",
  "platform": "twitter",
  "timeout": 60
}
```

## End Condition

Treat the workflow as complete only when:

- the graph build has completed,
- the simulation has been prepared and started,
- the report is complete,
- and the interview round either confirms the forecast chain or exposes a contradiction worth revising.

## What to Produce

When asked to use MiroFish, produce one or more of:

- a prediction brief
- an ontology sketch
- a simulation plan
- a report outline
- interview questions
- a follow-up analysis after the report

## Reference Files

- See [references/workflow-map.md](references/workflow-map.md) for the repository workflow.
- See [references/api-surface.md](references/api-surface.md) for the graph, simulation, and report surface.
- See [references/output-patterns.md](references/output-patterns.md) for the output shapes this skill should generate.
- See [references/worked-example.md](references/worked-example.md) for an end-to-end executable scenario with payloads, polling, quality gates, and failure recovery.
- See [references/runtime-contract.md](references/runtime-contract.md) for execution defaults, status checks, and failure handling.
