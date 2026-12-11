# Changelog

All notable changes to devin-helper are documented here.

Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
Versions are calendar-based (`YYYY-MM-DD`) until a semver scheme is adopted.

---

## [Unreleased]

### Changed

- Migrated workflows to Devin skills: `devin/workflow/*.md` moved to `devin/skills/<name>/SKILL.md` and now sync to `.devin/skills/<name>/` (legacy `.devin/workflows/` is no longer a slash-command source — `devin migrate workflows` exists upstream for old installs).
- Renamed Windsurf references to Devin: `windsurf/` moved to `devin/`, the sync target `.windsurf/` is now `.devin/`, and `scripts/lib/windsurf.sh` is now `scripts/lib/devin.sh`.

### Fixed

- Removed dead `bash .devin/hooks/log-workflow.sh` calls from `review-pr` and `increase-coverage` — that script was never synced.

### Added

- `templates/skill.md` skeleton for new skills.
- `validate.sh` now checks `devin/skills/*/SKILL.md`: `description:` required, `name:` must match directory.

