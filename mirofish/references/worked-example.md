# Worked Example

This example shows how to drive a MiroFish-style run from seed material to report and interviews.

Assume the backend base URL is `http://localhost:5001`.

## Scenario

Seed file: `seed-policy-brief.md`

Prediction requirement:

> Predict how city residents, delivery platforms, small restaurants, and regulators may react over the next 30 days if a draft policy limits late-night delivery in dense residential districts.

Additional context:

> Focus on public opinion, platform adaptation, and policy rollback risk.

## 1. Generate Ontology

Use multipart form data because the repository endpoint expects uploaded files.

```bash
curl -X POST "http://localhost:5001/api/graph/ontology/generate" \
  -F "files=@seed-policy-brief.md" \
  -F "simulation_requirement=Predict reactions to the late-night delivery restriction over 30 days" \
  -F "project_name=late-night-delivery-policy" \
  -F "additional_context=Focus on residents, platforms, restaurants, regulators, public opinion, adaptation, and rollback risk"
```

Expected response fields:

```json
{
  "success": true,
  "data": {
    "project_id": "proj_xxxx",
    "ontology": {
      "entity_types": [],
      "edge_types": []
    },
    "analysis_summary": "...",
    "total_text_length": 12345
  }
}
```

Quality gate:

- `entity_types` includes actors that can change the outcome.
- `edge_types` include causal or incentive-bearing relations.
- `analysis_summary` names the forecast target.

If the ontology is too broad, ask the user to narrow the time horizon or target outcome, then retry ontology generation.

## 2. Build Graph

```bash
curl -X POST "http://localhost:5001/api/graph/build" \
  -H "Content-Type: application/json" \
  -d '{
    "project_id": "proj_xxxx",
    "graph_name": "late-night-delivery-policy",
    "chunk_size": 500,
    "chunk_overlap": 50
  }'
```

Expected response:

```json
{
  "success": true,
  "data": {
    "project_id": "proj_xxxx",
    "task_id": "task_xxxx"
  }
}
```

Poll:

```bash
curl "http://localhost:5001/api/graph/task/task_xxxx"
```

Continue only when task status is completed and the result includes a `graph_id` or the project record has a `graph_id`.

If the task response does not expose `graph_id`, fetch the project:

```bash
curl "http://localhost:5001/api/graph/project/proj_xxxx"
```

Read `data.graph_id`:

```json
{
  "success": true,
  "data": {
    "graph_id": "mirofish_xxxx"
  }
}
```

If graph build fails:

- inspect the task message,
- verify `ZEP_API_KEY`,
- verify the ontology is present on the project,
- retry with smaller `chunk_size` if text processing is the suspected issue.

## 3. Create Simulation

```bash
curl -X POST "http://localhost:5001/api/simulation/create" \
  -H "Content-Type: application/json" \
  -d '{
    "project_id": "proj_xxxx",
    "graph_id": "mirofish_xxxx",
    "enable_twitter": true,
    "enable_reddit": true
  }'
```

Expected response includes:

```json
{
  "simulation_id": "sim_xxxx",
  "status": "created"
}
```

Quality gate:

- use both platforms for public-opinion scenarios;
- use one platform only when the seed scenario clearly belongs to a single communication mode.

## 4. Prepare Simulation

Pick `entity_types` from ontology types that represent active participants, not passive objects.

```bash
curl -X POST "http://localhost:5001/api/simulation/prepare" \
  -H "Content-Type: application/json" \
  -d '{
    "simulation_id": "sim_xxxx",
    "entity_types": ["Resident", "DeliveryPlatform", "Restaurant", "Regulator"],
    "use_llm_for_profiles": true,
    "parallel_profile_count": 5,
    "force_regenerate": false
  }'
```

Poll:

```bash
curl -X POST "http://localhost:5001/api/simulation/prepare/status" \
  -H "Content-Type: application/json" \
  -d '{
    "task_id": "task_xxxx",
    "simulation_id": "sim_xxxx"
  }'
```

Continue when status is `ready` or progress is 100.

Quality gate:

- profile count is not zero;
- entity types represent conflicting incentives;
- generated config exists.

If preparation fails:

- reduce `entity_types`,
- lower `parallel_profile_count`,
- retry with `force_regenerate: true`.

## 5. Start Simulation

```bash
curl -X POST "http://localhost:5001/api/simulation/start" \
  -H "Content-Type: application/json" \
  -d '{
    "simulation_id": "sim_xxxx",
    "platform": "parallel",
    "max_rounds": 80,
    "enable_graph_memory_update": false,
    "force": false
  }'
```

Poll:

```bash
curl "http://localhost:5001/api/simulation/sim_xxxx/run-status"
```

Inspect actions:

```bash
curl "http://localhost:5001/api/simulation/sim_xxxx/run-status/detail"
```

Quality gate:

- actions count increases;
- multiple actor types participate;
- there are visible disagreements or adaptations;
- the run reaches completed, stopped, or a useful stable state.

If the simulation stalls:

- check detail status,
- restart with a lower `max_rounds`,
- use `force: true` only when you intend to clear run logs and restart.

## 6. Generate Report

```bash
curl -X POST "http://localhost:5001/api/report/generate" \
  -H "Content-Type: application/json" \
  -d '{
    "simulation_id": "sim_xxxx",
    "force_regenerate": false
  }'
```

Poll:

```bash
curl -X POST "http://localhost:5001/api/report/generate/status" \
  -H "Content-Type: application/json" \
  -d '{
    "task_id": "task_xxxx",
    "simulation_id": "sim_xxxx"
  }'
```

Read sections while generation is running:

```bash
curl "http://localhost:5001/api/report/report_xxxx/sections"
```

Quality gate:

- report names the forecast target;
- includes alternative branches;
- links claims to simulated behavior, graph evidence, or agent actions;
- states confidence and caveats.

If report lacks a prediction chain, use report chat:

```bash
curl -X POST "http://localhost:5001/api/report/chat" \
  -H "Content-Type: application/json" \
  -d '{
    "simulation_id": "sim_xxxx",
    "message": "List the top causal links that moved the forecast and cite supporting evidence.",
    "chat_history": []
  }'
```

## 7. Interview Agents

Use targeted interviews after the report exposes weak links.

```bash
curl -X POST "http://localhost:5001/api/simulation/interview/batch" \
  -H "Content-Type: application/json" \
  -d '{
    "simulation_id": "sim_xxxx",
    "platform": "twitter",
    "timeout": 120,
    "interviews": [
      {
        "agent_id": 0,
        "prompt": "If enforcement is delayed by two weeks, would your position change? Why?"
      },
      {
        "agent_id": 3,
        "prompt": "What constraint would make you support a policy rollback?"
      }
    ]
  }'
```

Read history:

```bash
curl -X POST "http://localhost:5001/api/simulation/interview/history" \
  -H "Content-Type: application/json" \
  -d '{
    "simulation_id": "sim_xxxx",
    "platform": "twitter",
    "limit": 100
  }'
```

Quality gate:

- interviews test the weakest causal claims;
- contradictions are marked, not smoothed over;
- generic answers are treated as non-informative.
- stop after each key causal claim has supporting or refuting interview evidence, or after 3 rounds produce no new contradictions.

## 8. Decide Whether to Rerun

Rerun a stage when:

- ontology misses a major actor: regenerate ontology;
- graph has too few useful nodes/edges: rebuild graph or improve seed material;
- profiles lack conflict: prepare simulation again with narrower `entity_types`;
- simulation has no actions or no divergence: restart with adjusted `max_rounds` or platforms;
- report has no causal chain: regenerate report or use report chat to recover evidence;
- interviews contradict a core forecast: revise assumptions and rerun from ontology or simulation.

## Final Output

The final answer should include:

- forecast target;
- likely trajectory;
- alternative branches;
- evidence chain;
- confidence and caveats;
- interview findings;
- unresolved contradictions and recommended reruns.
