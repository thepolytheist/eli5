# Agent guide

This repo is an agent skill, `eli5`, packaged as a Claude Code plugin. The skill walks a
codebase and writes plain-language `ELI5.md` files explaining how its complex parts fit into
the whole. There is no application code and no build step: the product is markdown.

## Layout

- `skills/eli5/SKILL.md`: the workflow the agent follows. Its frontmatter `description`
  decides when the skill triggers, so keep it specific and under 1024 characters.
- `skills/eli5/references/`: `ranking.md` (choosing targets), `template.md` (ELI5.md
  skeleton), `style.md` (voice and depth), `upkeep.md` (the block left in a repo's agent
  instructions). SKILL.md links each one.
- `.claude-plugin/plugin.json` and `marketplace.json`: plugin metadata. Versions must match.
- `examples/tiny-app/`: a toy project plus the ELI5.md files and `AGENTS.md` upkeep block the
  skill should produce for it.
- `scripts/check.sh`: structural checks run in CI. `scripts/test-check.sh` tests it on small
  fixtures; add a case there when you fix a checker bug.
- `scripts/package.sh`: builds `dist/eli5-<version>.zip`, the release package.
  `scripts/bump-version.sh X.Y.Z` starts a release; a pushed `vX.Y.Z` tag on `main` runs
  `.github/workflows/release.yml`, which publishes the GitHub release.

## Commands

```bash
bash scripts/check.sh                 # manifests, SKILL.md frontmatter, links, example ELI5s
npx markdownlint-cli2 "**/*.md"       # markdown style
bash scripts/check.sh --eli5-only DIR # lint ELI5 output in another repo
bash scripts/test-check.sh            # regression tests for check.sh
claude --plugin-dir .                 # load this checkout as a plugin to try it
bash scripts/package.sh               # build the release zip into dist/
bash scripts/bump-version.sh X.Y.Z    # set the version in both manifests, date the changelog
```

Run the checks and `scripts/test-check.sh` before every commit; CI runs them plus
`shellcheck scripts/*.sh`.
`check.sh` verifies that link targets exist but not `#anchor` fragments; check those by eye.

## Rules for changes

- Change SKILL.md and the references together, so they never disagree about the marker
  format, section names, placement or length limits.
- If you change what an ELI5.md should look like, update `examples/tiny-app/` to match. The
  examples are the spec readers check against.
- If you change the upkeep block in `references/upkeep.md`, copy it to
  `examples/tiny-app/AGENTS.md` too.
- The marker line `<!-- eli5:generated commit=<sha> -->` and the `<!-- eli5:begin -->` /
  `<!-- eli5:end -->` block markers are a contract with `check.sh` and
  with existing users' repos. Don't change its format without a migration note.
- Add a CHANGELOG entry under `## [Unreleased]` for user-visible changes. To release, run
  `scripts/bump-version.sh` rather than editing versions by hand; `check.sh` fails if the
  manifests' version has no CHANGELOG section.
- Everything tracked under `skills/eli5/` ships in the release zip, so keep only skill files
  there.
- Keep instructions tool-agnostic where possible (plain shell and git), so the skill works
  in agents other than Claude Code.
