# Ranking complexity

The goal is to spend explanations where a newcomer would otherwise get lost. Complexity here
means **how hard this part is to understand from the outside**, not cyclomatic complexity.
Use judgment: the signals below are evidence, not a formula.

## Signals

Look at each folder (and at any file that stands out) and note which of these apply.

| Signal | How to check | Why it matters |
| --- | --- | --- |
| Size | `wc -l`, file count, nesting depth | More to hold in your head |
| Fan-in | grep for imports or uses of the module's name or path | Many things depend on it, so misunderstanding it spreads |
| Fan-out | its own imports | It coordinates many parts |
| Boundary role | names like `client`, `adapter`, `gateway`, `bridge`, `bindings`, `ffi`, `rpc`, `proto`, `serializer`, `migrations`, `sync`, `webhook`; network, DB, filesystem or process calls | It translates between two systems, and readers need both sides |
| State and timing | locks, queues, workers, caches, retries, event loops, global state | Behavior depends on order and history, not just inputs |
| Abstraction density | interfaces, generics, plugins/registries, metaprogramming, dependency injection, code generation | The real control flow is hidden |
| Churn | commit counts from `git log --name-only` (ignore it if the history is shallow or has only a handful of commits) | Often changed means often read, and often misread |
| Entry points | `main`, servers, CLIs, route tables, framework config | Where a reader starts tracing |
| Surprise | names that don't match behavior, legacy shims, "do not touch" comments, unusual layout | A newcomer would draw the wrong conclusion |

A part that is only large (a big table of constants, a long but flat list of handlers) ranks
lower than a small part on a boundary with tricky state.

## Selecting targets

1. **Always:** the root of the scope gets an ELI5.md. It is the map of the whole.
2. **Then:** each top-level subsystem folder that holds real source. Merge trivial siblings
   into the parent's "What's inside" list instead of giving each its own file.
3. **Then:** the highest-ranked deeper folders, and individual files that rank higher than
   their folder (these become sections in the folder's ELI5.md), until the budget is used.

**Budget** (unless the user sets `max`): about one ELI5.md per 20 source files, at most 40.
"Source files" means tracked code you'd actually explain: leave out tests, docs, config,
lockfiles, generated and vendored files. There is no minimum beyond the root: a small repo
with one real subsystem may need only one or two files. Coverage is not the goal: an ELI5 on a
simple folder is noise that teaches readers to skip ELI5 files.

**Non-source folders** (CI, infrastructure, deployment, schemas, build tooling) usually get a
line in the root's "What's inside". Give one its own ELI5.md only when it carries behavior a
newcomer must understand to change the project safely, such as a release pipeline with
signing, or infrastructure-as-code that defines how services connect.

**Prefer folders over files.** Only give a file its own section when it is the reason its
folder is hard to understand, or it is a bridge between systems.

**Skip** tests (mention in the parent how tests are organized, if that's non-obvious),
examples, docs folders, generated code, and anything already explained well by an existing
human-written README in that folder. You can link to that README from the parent instead.

## Recording the decision

Before writing, keep a list like this:

```text
.                      root      map of the whole project
src/payments/          folder    bridge: our order model <-> processor API, retries + idempotency
src/core/scheduler.ts  file      shared worker pool, ordering guarantees, high fan-in
web/                   folder    subsystem: browser UI
```

The one-line reason later becomes the "why this has an ELI5" line in your final report.
