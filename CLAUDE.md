# Tensegrity

An open-source TypeScript toolkit of reusable AI primitives, built on top of existing
SDKs (primarily the Vercel AI SDK) rather than competing with them.

## Goals

In priority order:

1. **Practical utility** — primitives that are reusable in production projects.
2. **Legibility** — a documented, readable implementation of the building blocks behind
   modern AI tooling.

Tensegrity is **not** an alternative to Mastra, which already covers most of this scope.
Its differentiators are being thin, legible and measured.

- Repository: `tensegritykit/tensegrity`
- npm scope: `@tensegritykit`

## Scope

### v1 packages (full depth)

| Package | Depends on    | Contents                                                                                                                                |
| ------- | ------------- | --------------------------------------------------------------------------------------------------------------------------------------- |
| `core`  | Vercel AI SDK | `Provider` interface (generate, stream, usage, cost), message history, streaming handler, retry/backoff, structured output, error types |
| `eval`  | `core`        | Dataset loaders, scorers, calibrated LLM judge, confidence intervals, regression diff, CLI report                                       |
| `rag`   | `core`        | Loaders (md/pdf/txt), chunker, in-memory/SQLite vector store, retriever, citation formatter                                             |

### Deferred packages

Built only when a consuming project requires them: `tool-use` (on `core`), `agentic`
and `mcp` (on `core` and `tool-use`).

### Out of scope for v1

`react`, landing page marketing sections, workflow automation, model router,
multi-agent orchestration, MCP OAuth, multi-tenant auth.

The first consuming project is undecided and must be chosen before work on `rag` begins.

## Design Rules

- Packages depend only on layers below them. No cycles.
- Only `core` touches the AI SDK. All other packages depend on the `Provider` interface.
- `VectorStore`, `EmbeddingProvider` and `Scorer` are plain interfaces with in-memory
  defaults and swappable adapters.
- `rag` and `mcp` expose themselves as tools, so `agentic` remains a small loop.
- Write a custom provider adapter only if the AI SDK lacks the provider or a required
  feature, or to demonstrate that the interface is swappable.
- API keys stay server-side. The browser calls a Next.js route handler.

## Depth Requirements

Depth means failure handling and measured design choices, not additional features.

**core:** retry that respects `Retry-After`, with jitter; timeouts and abort propagation
through streams; structured-output repair loop (validate with Zod, return the error to
the model, stop after N attempts); context-window strategies; per-call cost tracking; a
mock provider that injects 429s, mid-stream disconnects and malformed JSON. Prompt
caching and OpenTelemetry follow after `core` 0.1.0.

**rag:** chunking strategies compared using `eval` retrieval metrics; hybrid search
(BM25 + vectors with reciprocal rank fusion); reranking; metadata filters; content-hash
deduplication; citations with span offsets; abstain threshold.

## Eval Design

- **Datasets:** JSONL/CSV, Hugging Face (cached), and a private golden set of ~50
  hand-verified cases kept **outside the repository**, with a small public sample
  committed. Record the dataset content hash on every run. Maintain separate dev and
  held-out splits.
- **Scorers, cheapest first:** exact match, token F1, JSON-schema validity, tool-call
  correctness; then recall@k, MRR, nDCG; an LLM judge only for qualitative criteria.
- **Judge calibration:** report agreement with 30–50 hand labels (accuracy or Cohen's
  kappa) before relying on the judge. A model never grades its own output.
- **Statistics:** repeat stochastic cases, compute bootstrap confidence intervals,
  compare on identical cases, and flag a regression only when it exceeds noise.
- **Run records:** one JSON record per run. A cost cap halts a run with a typed error.
- **Build order:** single-case walking skeleton; then loaders, deterministic scorers and
  statistics (no API key required); judge last.

## Repository Layout

```
packages/{core,eval,rag}/        additional packages only when needed
examples/<name>/                 `pnpm example` + <name>.demo.tsx
apps/web/                        /playground + landing site, imports the demos
```

## Examples and Demos

- Each example runs with a single `pnpm example` command and includes a `.env.example`,
  seeded fake data, no external service dependencies, and expected output in its README.
- Each package's demo is built alongside the package. Packages without a visual surface
  ship a recorded terminal run.
- `demos.ts` lists `{ name, Demo }` entries rendered by `/playground` (dev mode or env
  flag only).
- Packages never import from `examples/` or `apps/` (enforced via ESLint
  `no-restricted-imports`).
- Every demo supports a mock mode. The public site never spends the project's API key,
  except for one rate-limited flagship demo (RAG scored with `eval`).

## Conventions

- pnpm workspaces, Node >= 22, ESM, TypeScript **~6.0** (`typescript-eslint` does not
  yet support 7).
- Strict shared configuration in `tsconfig.base.json` with project references. Build
  with `pnpm build`.
- Changesets for per-package versioning. Each package is published when complete,
  starting at 0.1.0.
- Tests run offline. Real API calls are recorded for replay, with keys and auth headers
  scrubbed.
- Conventional Commits. One component per branch and pull request once CI is in place.
- Never commit `.env` files. LICENSE, SECURITY.md and secret scanning are part of
  phase 0.

## Definition of Done (per component)

- Public types are written first and exported.
- Tests cover the success path and at least one failure path, and run offline.
- README documents the design decision and the alternatives rejected.
- Demo works in mock mode without an API key.

## Workflow

- Work one task at a time from the Notion board "Tensegrity — Task Board" (via the
  Notion MCP). Move a card to In progress when starting and to Done once its "Done when"
  criteria are met.
- Explain the reasoning behind implementation choices and flag common pitfalls.
- For each component, the maintainer defines the types and failure cases first; Claude
  then drafts the implementation for review.

## Status (25 December 2026)

Phases: 0 Foundation → `core` → `eval` → `rag`.

- **Done:** competitor review, npm and GitHub organizations, pnpm workspace, shared
  TypeScript configuration, package build and exports (`tsc -b`, no bundler;
  `pnpm check:exports` verifies packed tarballs import with types), lint and format
  (ESLint type-aware + Prettier), test runner (Vitest, tests beside source in
  `src/*.test.ts`, excluded from published files). `pnpm check` runs format, lint,
  typecheck and tests. CI pipeline (GitHub Actions on every pull request and push to
  `main`, Node 22 and 24).
- **Next:** Changesets release setup.
- **Then:** playground, boundary lint rule, LICENSE and secret scanning.

## Sources of Truth

- v1 Build Spec (scope and design): https://claude.ai/artifact/JVZ4S2Wgqex9gcncv7F7Mo
- Build Plan and Task Board: Notion, under "Tensegrity"

This file is a summary. If it conflicts with the spec, ask the maintainer before
proceeding.
