# Contributing

Thanks for helping. Issues and pull requests are welcome.

## Before you start

For anything larger than a wording fix, open an issue first describing the change to the
skill's behavior, so we can agree on it before you write it.

## Making a change

1. Edit the skill in `skills/eli5/`. Keep `SKILL.md` and `references/` consistent with each
   other.
2. If the expected output changes, update the golden files in `examples/tiny-app/`.
3. Run the checks:

   ```bash
   bash scripts/check.sh
   bash scripts/test-check.sh
   npx markdownlint-cli2 "**/*.md"
   ```

4. Try the skill on a real repository with `claude --plugin-dir .` and lint its output with
   `bash scripts/check.sh --eli5-only <that-repo>`. Mention in your pull request what you
   tried it on and anything that surprised you.
5. For user-visible changes, add an entry under `## [Unreleased]` in `CHANGELOG.md`.
   Maintainers set the version with `scripts/bump-version.sh` when releasing (see the
   README's "Releasing" section).

## Style

Follow `skills/eli5/references/style.md` for anything the skill writes, and keep the skill's
own instructions short: every line costs context in every run.
