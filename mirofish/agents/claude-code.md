# Claude Code Adapter

Use this folder as a skill package.

Start by reading `../SKILL.md`. Then load reference files only when the task needs them:

- `../references/runtime-contract.md` for live backend execution
- `../references/worked-example.md` for end-to-end API orchestration
- `../references/execution-playbook.md` for stage order
- `../references/workflow-map.md` for repository workflow mapping
- `../references/api-surface.md` for endpoint coverage
- `../references/output-patterns.md` for deliverable formats

Invocation prompt:

```text
Use the MiroFish skill in this folder. Read SKILL.md first, then use the referenced files needed for the task. Turn seed material into a graph-backed multi-agent prediction workflow.
```
