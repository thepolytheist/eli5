# Upkeep block

ELI5.md files go stale as soon as someone changes the code they describe. Agents working in
the repo later need to know the guides exist and when to update them, so the skill leaves a
short block in the repo's agent instructions.

## Where it goes

Use the first of these that applies, at the root of the repository (not the scope):

1. `AGENTS.md` exists: add the block there.
2. Only `CLAUDE.md` exists: add the block there.
3. Neither exists: create `AGENTS.md` containing just the block.

Other instruction files (`.github/copilot-instructions.md`, `.cursorrules` and so on) are
left alone. Mention in the report that they exist and don't carry the block.

## How to place it

- If the file already has a `<!-- eli5:begin -->` … `<!-- eli5:end -->` block, replace it in
  place, so there is only ever one.
- Otherwise append it to the end of the file, after one blank line.
- Change nothing outside the markers.
- **Always get the user's consent first.** Agent instruction files belong to the team, and
  many people don't want them changed without being asked. Show the target file and the
  block, then wait for a clear yes.
- The `upkeep` argument counts as consent given in advance: write the block without asking.
- If you can't get an answer (a headless or scripted run), don't write it. In the report,
  say the block was not added, name the file it would go in, and include the block itself so
  they can paste it in by hand. Tell them the rule rather than a one-off instruction: if
  the file has a `<!-- eli5:begin -->` … `<!-- eli5:end -->` block when they paste, replace
  it; otherwise append to the end. That way pasting never leaves two, even if the file
  changed after the report. That is the only way to add just the block. Rerunning the
  skill runs every step again, so also mention that, using `/eli5:eli5` in place of `/eli5`
  if the skill is installed as a plugin:
  - In a git repository: commit this run's guides first (the skill won't run with
    uncommitted changes, and a plain `git stash` leaves newly created guides behind), then `/eli5 refresh upkeep` adds the block and may also update
    guides that went stale since.
  - Outside git, where `refresh` isn't available: `/eli5 upkeep` adds the block but
    rewrites the guides too.
- If the user says no, skip it and report it as declined. Don't raise it again in the same
  run.

## The block

Copy it as is. Keep the marker lines exactly as written, because `check.sh` and later runs
look for them.

```markdown
<!-- eli5:begin -->
## ELI5 guides

This repository has generated `ELI5.md` files that explain, in plain language, how its parts
fit together. Each starts with an `<!-- eli5:generated commit=... -->` marker line.

When your work changes what a folder with an ELI5.md does, who uses it, or what it relies
on, update the guides before you finish:

1. Commit your code changes first. The eli5 skill won't run with uncommitted changes.
2. Run the eli5 skill in refresh mode: `/eli5 refresh`, or `/eli5:eli5 refresh` if it is
   installed as a plugin. If the skill isn't available, edit the affected ELI5.md by hand,
   keeping its structure and its marker line.
3. If you added a new subsystem, say so to the user; a full eli5 run may be worth it.

Never edit an ELI5.md that has no marker line unless asked: a person wrote it.
<!-- eli5:end -->
```
