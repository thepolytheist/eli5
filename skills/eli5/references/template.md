# ELI5.md template

Copy the skeleton below and fill it in. Leave out any section that would be empty or padded:
only the marker, the title, the opening sentence and **Where it fits** are required.
**Bridges** appears only for parts that connect two different systems.

The marker must be the very first line, holding the short commit hash (`git rev-parse --short
HEAD`) the explanation was written against. The skill uses it to tell its own files from
human-written ones, and to find stale ones on `refresh`.

````markdown
<!-- eli5:generated commit=abc1234 -->
# <Folder or module name>

<One sentence: what this is and why the project needs it, in plain words.>

## Where it fits

<2–5 sentences or bullets. Who uses this (callers, users, other subsystems)? What does it rely
on? Where does data come in and go out? Link to neighbors:>

- Used by [the API layer](../api/ELI5.md) to …
- Relies on [storage](../storage/ELI5.md) for …
- Up one level: [project overview](../ELI5.md)

## What's inside

<One line per meaningful part. Name the part, say its job. Don't list every file.>

- `router/`: decides which handler gets each request.
- `session.ts`: remembers who is logged in between requests.

## Bridges

<Only when this connects two systems. Name both sides, what crosses the boundary, and how it
is translated. Implementation detail is welcome here when it's what a reader needs.>

**Our side → their side:** <the shapes and calls on each side, the mapping between them,
errors and retries, versioning, anything that fails in non-obvious ways.>

## `some-file.ext`

<Optional per-file section, for a single file that is the hard part of this folder. Same
voice: what it's for, how it fits, what's surprising.>

## Gotchas

<Things that surprise people: ordering assumptions, hidden coupling, legacy names, "this
looks unused but isn't". Skip the section if there are none.>
````

## Length

Aim for under 80 lines; the hard ceiling is about 120. If you can't fit it, the folder
probably needs child ELI5.md files instead of a longer parent.
