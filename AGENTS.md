# Agent guide

This repo is an agent skill, `eli5`, packaged as a Claude Code plugin. The skill walks a
codebase and writes plain-language `ELI5.md` files explaining how its complex parts fit into
the whole. There is no application code and no build step: the product is markdown.

## Layout

- `skills/eli5/SKILL.md`: the workflow the agent follows. Its frontmatter `description`
  decides when the skill triggers, so keep it specific and under 1024 characters.
- `skills/eli5/references/`: `ranking.md` (choosing targets), `template.md` (ELI5.md
  skeleton), `style.md` (voice and depth). SKILL.md links each one.
- `.claude-plugin/plugin.json` and `marketplace.json`: plugin metadata. Versions must match.
- `examples/tiny-app/`: a toy project plus the ELI5.md files the skill should produce for it.
- `scripts/check.sh`: structural checks run in CI.

## Commands

```bash
bash scripts/check.sh                 # manifests, SKILL.md frontmatter, links, example ELI5s
npx markdownlint-cli2 "**/*.md"       # markdown style
bash scripts/check.sh --eli5-only DIR # lint ELI5 output in another repo
claude --plugin-dir .                 # load this checkout as a plugin to try it
```

Run both checks before every commit; CI runs them plus `shellcheck scripts/*.sh`.
`check.sh` verifies that link targets exist but not `#anchor` fragments; check those by eye.

## Rules for changes

- Change SKILL.md and the references together, so they never disagree about the marker
  format, section names, placement or length limits.
- If you change what an ELI5.md should look like, update `examples/tiny-app/` to match. The
  examples are the spec readers check against.
- The marker line `<!-- eli5:generated commit=<sha> -->` is a contract with `check.sh` and
  with existing users' repos. Don't change its format without a migration note.
- Bump `version` in both manifests and add a CHANGELOG entry for user-visible changes.
- Keep instructions tool-agnostic where possible (plain shell and git), so the skill works
  in agents other than Claude Code.
