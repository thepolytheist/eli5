# Style guide

Write for a capable newcomer: a developer who joined the team today, or a stakeholder who can
read code slowly but hasn't seen this codebase. "Explain like I'm five" means **simple
language and the big picture first**, not baby talk.

## Voice

- Plain words, short sentences, active voice. "The scheduler hands jobs to workers," not "Job
  dispatch is facilitated by the scheduling subsystem."
- Lead with purpose, then relationships, then contents. Readers want *why* before *what*.
- Name things the way the code does (folder, module and type names in backticks), so readers
  can search for them.
- Define a project-specific term the first time you use it, in a few words.
- An analogy is fine if it clarifies a relationship; use at most one per file and never in
  place of the real explanation.

## Depth

Stay at the level of "what role does this play". Go deeper only when the depth *is* the role:

- **Go deeper** for bridges between systems (wire formats, mapping rules, retries, auth
  handshakes), for ordering or concurrency guarantees other parts rely on, and for invariants
  that break things silently if violated.
- **Stay shallow** on algorithms internal to one function, on configuration options, and on
  anything a reader can learn in a minute by opening the file.

## Do and don't

| Don't | Do |
| --- | --- |
| "This folder contains `a.ts`, `b.ts`, `c.ts`, `d.ts`." | "`a.ts` and `b.ts` parse incoming orders; the rest format replies." |
| Paste code or restate function signatures | Say what the function is *for* and who calls it |
| "Handles various utility functions." | "Date and money helpers shared by checkout and invoicing." |
| Guess at behavior you didn't read | Say "appears to" or leave it out |
| Repeat the parent ELI5 | Link up to it and add only what's new at this level |
| Explain how to run or deploy the project | Leave that to the README; link to it if relevant |

## Accuracy

Every claim must come from code you read during this run. Prefer leaving a point out to
stating it wrong: a confident wrong ELI5 is worse than none. When behavior depends on runtime
configuration you can't see, say which setting controls it.

## Formatting

- One `#` title per file, `##` for sections.
- Relative links only, pointing at real files or folders.
- No badges, emoji, tables of contents or "last updated" lines (the marker carries the commit).
