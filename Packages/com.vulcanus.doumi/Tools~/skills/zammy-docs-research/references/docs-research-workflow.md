# Docs research workflow

This reference defines the read-only research procedure and the evidence handoff consumed by Lua, Component, Settings, Playtest, and Router workflows.

## Select the search tool

Choose the tool from the declared research target, not from a keyword-only match in the user's message.

| Research target | MCP alias | Tool | Search scope |
| --- | --- | --- | --- |
| Framework behavior, public docs, or errors | `zammy_docs` | `docs.search` | ZammySmith guide, public docs, and error handbook |
| Lua API behavior | `zammy_docs` | `docs.search_lua_api` | ZammySmith Lua API references |

Both tools require the following arguments:

```json
{
  "query": "plain text research query",
  "topK": 5
}
```

Use the `topK` value required by the current tool contract. Do not add fields that are not present in the live tool contract.

## Read the structured search result

The Docs MCP search tools return the machine-readable search payload in the
MCP `structuredContent` object. The current output schema requires top-level
`sufficient` and `results` fields. Read these fields directly from that object:

- `sufficient`
- `results`
- `error` when the search fails

Each `results` item contains `title`, `documentType`, `snippet`, `score`,
`sourceUrl`, and `resourceUri` in the current schema. `title` is required;
the other fields are nullable and a `null` value is meaningful. Do not replace a
nullable field with a guessed value or silently treat it as an absent result.
`content` may contain a human-readable summary, but it is not the canonical search
payload. Do not parse JSON embedded in `content.text` or treat that text as a
substitute for `structuredContent`.

If the MCP client does not expose `structuredContent`, report that the response
does not match the current Docs MCP contract instead of inventing fields or
silently relying on a serialized text fallback.

## Read a Markdown document

After `docs.search` or `docs.search_lua_api` returns a result with `resourceUri`, retrieve the complete Markdown source when the snippet is not sufficient to confirm the documented behavior.
Use the fixed `zammy_docs` alias and pass the exact `resourceUri` returned by the search result.

```json
{
  "resourceUri": "zammy-docs://guide/Writing-and-Applying-Lua-Scripts.md"
}
```

`docs.read_document` is a read-only, idempotent, low-risk tool. It accepts canonical Markdown resource URIs for any document type, including `api`, `guide`, `example`, `error`, and `lsp`. Do not invent or rewrite a URI.

## Query and retry procedure

1. State the research question and the target domain before searching.
2. Include known type names, event names, service names, lifecycle stages, or error identifiers in the initial query.
3. Search with the selected tool through `zammy_docs`.
4. If `sufficient` is false or `results` is empty, preserve confirmed terms, add one concrete missing concept, and search again.
5. Stop when the result is sufficient or when another query cannot be made more specific from confirmed context.
6. For any search result that needs more context, call `docs.read_document` with its returned `resourceUri` and use the returned Markdown as the authoritative document evidence.
7. Do not use an insufficient result as evidence for a mutation or source change.

## Result fields

The Docs MCP `structuredContent` response contains `sufficient` and `results`.
Each result may contain:

- `title`
- `documentType`
- `snippet`
- `score`
- `sourceUrl`
- `resourceUri`

The nullable `error` field contains an object with `code` and `message` when the
search reports an error. Keep the response's values and do not replace `null` or
missing fields with guessed API facts.

## Evidence handoff

Return this Markdown block to the downstream Skill or Router. Include one evidence item for each result used as a source of truth.

```markdown
## Docs research handoff

- Tool: `docs.search` | `docs.search_lua_api`
- MCP alias: `zammy_docs`
- Query: <exact query>
- topK: <requested value>
- Sufficient: `true` | `false`
- Follow-up query: <query used for the next search, or `none`>

### Evidence

- Title: <title when present>
  - Document type: <documentType when present>
  - Snippet: <snippet when present>
  - Score: <score when present>
  - Source URL: <sourceUrl when present>
  - Resource URI: <resourceUri when present>

### Full document evidence

- Read tool: `docs.read_document` when used
- Resource URI: <exact resourceUri passed to the read tool>
- Markdown content: <relevant confirmed content from the returned document>

### Gaps or stop reason

- <missing evidence, insufficient result, or `none`>

### Error

- Code: <error.code when present>
- Message: <error.message when present>
```

Only the search response and confirmed user context may be included in the handoff. The receiving Skill owns its own input validation, mutation procedure, read-back, and validation.
