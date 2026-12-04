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
