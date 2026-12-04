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
- If a user is present, show the block and the target file and ask before writing. If they
  decline, skip it and say so in the report. If running unattended, write it and say so in
  the report.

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
