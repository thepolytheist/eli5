# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Fixed

- `check.sh` no longer link-checks text inside a code block that contains a shorter or
  different fence (a nested Markdown example). As in CommonMark, a fence now closes only on
  the same character, at least as long, with no info string. ([#6](https://github.com/thepolytheist/eli5/issues/6))

### Added

- `scripts/test-check.sh`: regression tests for `check.sh`, run in CI.

## [0.3.0] - 2026-12-04

### Added

- Release packages: each GitHub release carries `eli5-<version>.zip` (the skill folder, ready
  to upload where skills are added as a zip) and a `.sha256` checksum. Built by
  `scripts/package.sh` and published by the new Release workflow when a `vX.Y.Z` tag is
  pushed.
- `scripts/bump-version.sh` sets the version in both manifests and dates the changelog.
- `SKILL.md` declares `license: 0BSD`.
- `check.sh` fails if the manifests' version has no `CHANGELOG.md` section.

## [0.2.1] - 2026-12-04

### Changed

- The upkeep block now always requires consent. The skill asks before touching
  `AGENTS.md` or `CLAUDE.md`, the new `upkeep` argument gives consent in advance, and runs
  that can't ask (headless or scripted) leave the files alone and report it.
- `marketplace.json` has a description (clears a `claude plugin validate` warning).

## [0.2.0] - 2026-12-04

### Added

- Upkeep block: the skill now leaves a marked "ELI5 guides" section in the repo's
  `AGENTS.md` (or `CLAUDE.md`) telling future agents to refresh guides after changing the
  code they describe. See `skills/eli5/references/upkeep.md`.
- `check.sh` validates the upkeep block: required for examples, noted when missing under
  `--eli5-only`, and an error when duplicated or malformed.

## [0.1.0] - 2026-12-03

### Added

- ELI5 skill: `SKILL.md` plus ranking, template, and style references.
- Claude Code plugin and marketplace manifests.
- Example ELI5 output under `examples/tiny-app`.
- CI with markdownlint and `scripts/check.sh`.
