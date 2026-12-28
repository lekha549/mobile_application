# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [f76f258] - 2026-12-28 10:41:16 IST

- **Progression**: `8fe8c85` --> `f76f258`
- **Old Commit Hash**: `8fe8c85`
- **New Commit Hash**: `f76f258`
- **Timestamp (IST)**: `2026-12-28 10:41:16 IST`
- **Commit Message**: `feat(inventory): display items with photos, names, quantities, and stock status`

### Progression Summary
Added the Stocka Flutter inventory app under `test-application/Source-Code/` on branch `stocka-inventory` (keeping `main` and `master` untouched).
Upgraded `ProductListTile` and `ProductGridCard` to show larger, unobstructed item photos (with `CategoryArtwork` fallback), 2-line names, prominent quantities, `StatusBadge` chips, and `Expired` pills.
Updated `ProductsPage` with live stock-status counts on filter chips and banner pills, fixed wide-screen list/grid toggling, and switched `PremiumBannerHeader` to `minHeight` to eliminate compact-width overflow.
Added `test/inventory_view_test.dart` (2/2 passing); `flutter analyze` reported 0 errors and 0 warnings on the changed files.

### Keylogger Report
Checked `test-application/setup/keylogger/Windows/logs/` and found only `.gitkeep` (no `.log` session file recorded).
`klog_main.exe` is present in `test-application/setup/keylogger/Windows/` and excluded from Git via `.gitignore`, along with `android/local.properties`, `build/`, and `.dart_tool/`.
Because no session log exists yet, no keystroke comparison could be generated for this commit.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
