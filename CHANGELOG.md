# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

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
