# eli5

[![CI](https://github.com/thepolytheist/eli5/actions/workflows/ci.yml/badge.svg)](https://github.com/thepolytheist/eli5/actions/workflows/ci.yml)
[![License: 0BSD](https://img.shields.io/badge/license-0BSD-blue.svg)](LICENSE)

An agent skill that generates simplified, high-level summaries throughout a codebase. When
only an agent has been working in a repo, it leaves behind a guide a human can follow.

The skill walks the source tree, judges which folders and files are hardest to understand
from the outside, and writes an `ELI5.md` next to them. Each one explains **how that piece
fits into the project as a whole**: who uses it, what it relies on, and what's inside. It
only goes into implementation detail where that detail is the point, such as a module
bridging two systems.

See [`examples/tiny-app/`](examples/tiny-app/ELI5.md) for what the output looks like.

## Installation

### As a Claude Code plugin

Tested with Claude Code 2.1.335.

```bash
claude plugin marketplace add thepolytheist/eli5
claude plugin install eli5@eli5
```

Or run `/plugin marketplace add thepolytheist/eli5` inside a Claude Code session, then
install `eli5` from the `/plugin` menu.

### As a plain skill

The skill is a standard `SKILL.md` folder, so any agent that supports Agent Skills can use
it. Copy it into your agent's skills directory; for Claude Code that is `~/.claude/skills`:

```bash
git clone https://github.com/thepolytheist/eli5.git
mkdir -p ~/.claude/skills
cp -r eli5/skills/eli5 ~/.claude/skills/eli5
```

### As a zip

Each [GitHub release](https://github.com/thepolytheist/eli5/releases) has an
`eli5-<version>.zip` holding the skill folder (`eli5/SKILL.md` plus its references), with a
`.sha256` checksum beside it. Upload it wherever skills are added as a zip, or unzip it into
your agent's skills directory.

## Usage

Ask your agent in plain words, or invoke the skill directly. Installed as a plugin, the
command is namespaced as `/eli5:eli5`; copied in as a plain skill, it is `/eli5`.

```text
/eli5                       # whole repository
/eli5 src/billing           # only one area
/eli5 max=10                # cap how many ELI5.md files are written
/eli5 refresh               # update only ELI5s whose code changed since they were written
/eli5 upkeep                # add the AGENTS.md upkeep block without asking
```

What it does:

1. Inventories tracked files, skipping generated, vendored and binary content.
2. Builds a picture of the whole system before explaining any part of it.
3. Ranks folders and files by how hard they are to understand: size, how much depends on
   them, churn, state and timing, and whether they bridge two systems.
4. Writes one `ELI5.md` per chosen folder. A particularly complex file gets its own section
   inside its folder's ELI5.md.
5. Adds a short "ELI5 guides" block to the repo's `AGENTS.md` (or `CLAUDE.md`), telling
   future agents to run `refresh` after changing code a guide describes. The block sits
   between `<!-- eli5:begin -->` and `<!-- eli5:end -->` markers, so re-runs replace it
   rather than duplicate it. **It never touches those files without your OK:** it asks
   first, or you can pass `upkeep` to agree in advance. Headless runs that can't ask leave
   the files alone and say so.
6. Checks its links and reports what it wrote and skipped.

The skill asks you to commit or stash any changes before it writes anything, since each
guide records the commit it describes.
Generated files start with `<!-- eli5:generated commit=<sha> -->`. The skill uses that marker
to find stale files on `refresh`, and it **never overwrites an ELI5.md without it**, so
human-written ones are safe.

## Development

The repo is markdown and JSON with no build step. The layout:

```text
skills/eli5/SKILL.md        the skill's workflow
skills/eli5/references/     ranking rules, ELI5.md template, style guide
.claude-plugin/             plugin and marketplace manifests
examples/tiny-app/          sample project with golden ELI5.md output and upkeep block
scripts/check.sh            structural checks (needs bash and jq)
scripts/test-check.sh       regression tests for check.sh
scripts/package.sh          builds dist/eli5-<version>.zip, the release package
scripts/bump-version.sh     sets the version everywhere and dates the changelog
```

Run the checks:

```bash
bash scripts/check.sh
bash scripts/test-check.sh
npx markdownlint-cli2 "**/*.md"
```

Lint the ELI5 output of a run on another repository:

```bash
bash scripts/check.sh --eli5-only path/to/other-repo
```

### Releasing

1. Add notes under `## [Unreleased]` in `CHANGELOG.md` as changes land.
2. Run `bash scripts/bump-version.sh X.Y.Z`. It sets the version in both manifests and
   turns the Unreleased notes into a dated `X.Y.Z` section. Merge that to `main`.
3. Tag the merge commit and push the tag:

   ```bash
   git tag vX.Y.Z && git push origin vX.Y.Z
   ```

The Release workflow checks that the tag is on `main` and matches the manifests, runs
`check.sh`, builds the zip with `scripts/package.sh`, and publishes a GitHub release with
the zip, its checksum and the changelog section as notes. Every CI run also uploads the zip
as a build artifact, so you can inspect it before releasing.

To try local changes in Claude Code, start it with `claude --plugin-dir .` from this folder.

See [CONTRIBUTING.md](CONTRIBUTING.md) before opening a pull request.

## License

[0BSD](LICENSE)
