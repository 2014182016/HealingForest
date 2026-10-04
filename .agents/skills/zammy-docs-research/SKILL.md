---
name: zammy-docs-research
description: "Research ZammySmith guide, error handbook, public docs, and Lua API references without changing project state."
---

# ZammySmith Docs research

## Use this skill

1. Use this Skill for read-only research of ZammySmith framework behavior, errors, public documentation, or Lua APIs.
2. Read `references/docs-research-workflow.md` before starting a search.
3. Select the general or Lua API search route from the documented research target. When a search result provides `resourceUri` and its snippet is insufficient, retrieve the full Markdown document with `docs.read_document` using that exact value. This tool supports canonical `zammy-docs://{documentType}/.../*.md` resource URIs returned by Docs search; do not construct or rewrite a URI.
4. Use the fixed Docs MCP alias `zammy_docs` and follow the reference's current tool contract.
5. Read `sufficient`, `results`, and `error` from the MCP result's `structuredContent` object when the client exposes it. Treat `content` as optional human-readable context, not as a JSON payload to parse.
6. Return confirmed Markdown evidence in the handoff format defined by the reference.

## Research boundaries

- This Skill is read-only and does not change project state.
- Do not use Editor MCP tools or infer API facts that are absent from the confirmed Docs evidence.
- Never construct, normalize, or substitute a `resourceUri`; use only the value returned by the Docs search.

## Reference map

- Read `references/docs-research-workflow.md` for tool selection, current MCP schemas, query refinement, Lua document retrieval, response fields, and the evidence handoff format.
- Runtime input and output fields come from the connected `zammy_docs` server's live `tools/list` result. The maintainer snapshot is a regression baseline.
