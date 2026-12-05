---
name: eli5
license: 0BSD
description: Walks a codebase, finds its most complex files and folders, and leaves plain-language ELI5.md guides next to them explaining how each piece fits into the project as a whole. Use when asked to explain, document, or onboard someone onto a repository, to "leave ELI5s", to make agent-written code understandable to humans, or to refresh existing ELI5.md files after changes.
---

# eli5

Leave behind `ELI5.md` files that let a human who has never seen this codebase understand
**what each important part is for and how it connects to the rest**. You are writing a map,
not a reference manual.

## Arguments

All optional, given in plain words or `key=value` form:

- **scope**: a path to limit the walk to (default: repository root).
- **max**: the most ELI5.md files to write or update (default: see the budget in
  [ranking](references/ranking.md)).
- **refresh**: only update ELI5.md files this skill wrote earlier whose code has since changed.
- **upkeep**: consent in advance to adding or updating the upkeep block in the repo's agent
  instructions (step 7), so the skill doesn't stop to ask.

## Workflow

Work through these steps in order. Don't start writing until step 5.

### 1. Inventory the tree

- List tracked files with `git ls-files` (inside `scope`). Outside a git repo, use `find`
  and skip anything a `.gitignore` would exclude.
- Drop what no human needs explained: vendored and third-party code, generated files, build
  output, lockfiles, binaries and media, minified bundles, snapshot/fixture data, and existing
  `ELI5.md` files.
- Gather cheap numbers: lines per file (`wc -l`), files per folder, and churn
  (`git log --since=1.year --name-only --format= | sort | uniq -c | sort -rn | head -50`).
  If the clone is shallow or has only a few commits, skip churn.

### 2. Map the whole system first

Before judging any single part, understand the project as a whole. Read the README, the
package/build manifests, the entry points (main files, servers, CLIs, route tables) and skim
each top-level folder. Write yourself a short private sketch:

- what the project does, and for whom, in one or two sentences
- its major subsystems and what each owns
- how data and control flow between them (requests in, storage, outputs, external services)

Every ELI5.md is written against this sketch. A file that only makes sense in isolation is
a failure: the point is always *how this fits*.

### 3. Rank complexity and choose targets

Follow [ranking](references/ranking.md). In short: score folders and files by judgment
against signals like size, how many things depend on them, churn, and whether they sit on a
boundary between two systems. Then pick targets under the budget: the root, each top-level
subsystem, then the highest-ranked deeper folders and files.

Write the target list down (path, kind, one-line reason) in your working notes before moving
on. If the user is present and the list is long or surprising, show it and let them adjust;
if you are running unattended, go ahead.

### 4. Check what already exists

First, inside a git repository, run `git status --porcelain` before writing anything. If
anything is uncommitted, stop and ask the user to commit or stash it. That includes edits
to existing ELI5.md files, which a rewrite would lose. The marker records `HEAD`, and a guide
also describes its callers in other folders, so the whole tree must match that commit;
otherwise a later `refresh` can't tell when a guide is wrong. Files this run writes come
after the check, so they never block it. If running unattended, report this and write
nothing.

Then, for each target folder, look for an existing `ELI5.md`:

- **No file:** write a new one (except in `refresh` mode, below).
- **No file, in `refresh` mode:** skip it. Refresh never adds new files.
- **File whose first line is the eli5 marker:** it's ours, so it may be rewritten. Outside
  `refresh` mode, always rewrite it. `refresh` needs git; outside a repository, say it isn't
  supported and stop. In `refresh` mode, rewrite it only if one of these holds, and otherwise
  leave it as is and report it as unchanged:
  - `git diff --name-only <commit> HEAD -- <folder> <related paths> ':(exclude,glob)**/ELI5.md'`
    lists changes. `<related paths>` are the files and folders outside `<folder>` that the
    guide names in **Where it fits** (its callers and dependencies), so a change in a
    consumer is noticed too. The diff compares commits and leaves out ELI5.md files, so
    committing a guide doesn't make it look stale.
  - The marker's commit no longer exists (history was rewritten).
  - It links to a child ELI5.md that no longer exists.
  - A generated ELI5.md exists in a folder below it, with no ELI5.md in between, and it
    doesn't link to it.
- **File without the marker:** a human wrote it. **Never overwrite or append to it**, even to
  add a per-file section for a file in that folder. Skip the whole folder and list it in the
  report.

### 5. Write the ELI5.md files

There is **one `ELI5.md` per folder**. When a single file earns its own explanation, give it
a `` ## `filename.ext` `` section inside its folder's ELI5.md. Don't create per-file ELI5
files. Readers should only ever have to look for one name.

Use the [template](references/template.md) and follow the [style guide](references/style.md).
The essentials:

- The first line is exactly `<!-- eli5:generated commit=<sha> -->`, where `<sha>` is the
  output of `git rev-parse --short HEAD` (7–40 lowercase hex characters). Outside git, use
  `0000000`.
- Open with one sentence saying what this is, in words a new teammate would use.
- **Where it fits** comes before **What's inside**: who uses this, what it relies on, and links
  to neighboring ELI5.md files.
- Stay above implementation detail. The exception is a **Bridges** section, for parts that
  connect two different systems (an API client, an adapter, a serializer, an FFI layer, a
  queue consumer). There, explain the contract and translation on both sides, because that is
  exactly what a reader needs.
- Keep each file short: aim for under 80 lines. No code dumps, and no restating function
  signatures.
- Links are relative to the ELI5.md they're in. Each ELI5.md links up to the nearest ancestor
  ELI5.md, and each parent links down to its child ELI5s. Link siblings only when they
  actually interact.
- Only claim what you verified by reading the code. You don't need to read every line of a
  large file: read its exports, its top-level structure and a few of its call sites, and keep
  your claims within what you read. If you're unsure, say so or leave it out.
- If a file runs long, trim in this order: the "What's inside" list, then per-file sections
  (move them to a child folder's ELI5.md if one is warranted), then Gotchas. Keep "Where it
  fits" and Bridges whole.

Write nothing except `ELI5.md` files and the upkeep block in step 7. Don't edit source,
READMEs or config.

### 6. Scale out on large repositories

If you have a way to run subagents and there are more than about eight targets, split the
work by top-level subsystem. Give each subagent your system sketch from step 2, its target
list, the template and style guide, and the rule about human-written files. Afterwards, read
every result yourself and fix cross-links and contradictions between them.

### 7. Leave upkeep instructions

Guides go stale when later work changes the code, and agents doing that work won't know the
guides exist unless the repo tells them. Add or update the eli5 upkeep block in the repo's
agent instructions file, following [upkeep](references/upkeep.md): it says which file gets
it, how to place it between its `<!-- eli5:begin -->` and `<!-- eli5:end -->` markers
without touching anything else. **Never write it without the user's consent:** ask first,
unless they passed `upkeep`. Do this in `refresh` mode too, so
older repos pick it up.

### 8. Verify and report

- Every relative link in every ELI5.md you wrote resolves. In `refresh` mode, also check
  the generated ELI5s you left unchanged, and rewrite any whose links point at a missing
  file or that lack a link down to a child ELI5.md. If this skill's repository is available,
  `bash scripts/check.sh --eli5-only <repo>` checks links, markers and the upkeep block.
- Every file starts with the marker and stays under about 120 lines.
- The agent instructions file has exactly one eli5 upkeep block, if the user agreed to it.
- Parent and child ELI5s link to each other where both exist.

Finish with a short table: path, action (written / updated / skipped-human / unchanged), and
one line on why it was chosen. Add a line for the upkeep block (added / updated / declined / not asked). Mention any area you thought was complex but left out because
of the budget.
