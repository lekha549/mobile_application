# Stocka — Implementation Plan

## 1. Goal

**App Name:** Stocka (`stocka`)  
**Package ID (proposed):** `com.example.stocka`  
**Platforms:** Android, Web (Chrome preview)  
**Working Folder:** `Source-Code/`

**Restated from Statement & Outcome:**  
Communities need practical guidance to manage supply inventory both before and during an incident. **Stocka** organizes essential safety information, response steps, and supply records in one offline-first mobile app so users can act confidently. When opened, users can maintain organized supply inventory records, update entries over time (with a tracked history), and retrieve a clear summary of current readiness status.

No login or cloud backend is required for v1.

---

## 2. Screens & Bottom Navigation

### Bottom Navigation Bar (Material 3 `NavigationBar`, 4 tabs)

| Tab | Icon | Screen | One-line purpose |
|---|---|---|---|
| **Status** | `dashboard_outlined` | `StatusScreen` | Shows overall readiness overview, stock counts by health state, low/expiring alerts, and quick access to a copyable status summary. |
| **Inventory** | `inventory_2_outlined` | `InventoryScreen` | Displays searchable, filterable supply records with category chips, status badges, and a button to add new items. |
| **Guidance** | `shield_outlined` | `GuidanceScreen` | Organizes essential safety information and step-by-step response checklists grouped into *Before* and *During* an incident. |
| **Activity** | `history_outlined` | `ActivityScreen` | Shows a chronological audit log of every inventory update (added, restocked, used, adjusted, removed) with simple filters. |

### Secondary Screens & Sheets

| Screen / Sheet | One-line purpose |
|---|---|
| `ItemDetailScreen` | Displays full details for one supply record, quick `+` / `−` quantity adjustment controls, expiry status, and per-item update history. |
| `ItemFormScreen` | Creates or edits a supply record (name, category, quantity, unit, minimum threshold, expiry date, location, notes) with inline validation. |
| `GuideDetailScreen` | Shows safety instructions and interactive checkable response steps for a selected guide, persisted offline. |
| `StatusSummaryScreen` | Renders a clean, plain-text summary of current inventory status, critical shortages, and expiring items ready to copy or share. |
| `SettingsSheet` | Lets users toggle theme mode (`System` / `Light` / `Dark`), reset sample data, or clear completed checklist ticks. |

---

## 3. Data Model & Offline-First Persistence

### Core Models (`Source-Code/lib/models/`)

- **`SupplyCategory` (enum):** `water`, `food`, `firstAid`, `powerLight`, `tools`, `hygiene`, `other`
- **`StockStatus` (computed enum):** `ok`, `low`, `outOfStock`, `expiringSoon` (within 30 days), `expired`
- **`SupplyItem`:**
  - `id` (`String`), `name` (`String`), `category` (`SupplyCategory`)
  - `quantity` (`int`), `unit` (`String`, e.g., `bottles`, `cans`, `kits`), `minThreshold` (`int`)
  - `location` (`String`), `expiryDate` (`DateTime?`), `notes` (`String`)
  - `updatedAt` (`DateTime`)
- **`LogActionType` (enum):** `added`, `restocked`, `used`, `edited`, `removed`
- **`InventoryLogEntry`:**
  - `id` (`String`), `itemId` (`String`), `itemName` (`String`)
  - `action` (`LogActionType`), `delta` (`int`), `resultingQuantity` (`int`)
  - `note` (`String`), `timestamp` (`DateTime`)
- **`GuidePhase` (enum):** `beforeIncident`, `duringIncident`
- **`ChecklistStep`:** `id` (`String`), `text` (`String`), `isDone` (`bool`)
- **`SafetyGuide`:**
  - `id` (`String`), `phase` (`GuidePhase`), `title` (`String`), `summary` (`String`)
  - `keyTips` (`List<String>`), `steps` (`List<ChecklistStep>`)
- **`AppSettings`:** `themeMode` (`system` / `light` / `dark`), `seeded` (`bool`)

### Persistence Strategy

- **Approach:** Offline-first JSON storage via `shared_preferences` behind a `StorageRepository` interface (`LocalStorageRepository` implementation + `InMemoryStorageRepository` for tests).
- **Why `shared_preferences` over SQLite for v1:** Targets both `android` and `web` from Step 3 without WASM/native web setup friction, persists reliably across restarts, supports schema versioning (`schemaVersion: 1`), and keeps dependencies minimal. The repository interface allows upgrading to SQLite/Drift later if datasets grow large.
- **State management:** Built-in Flutter `ChangeNotifier` (`StockaController`) wired through `ListenableBuilder` / `InheritedNotifier` — zero extra state-management packages needed.
- **Seed data:** First launch populates realistic community starter supplies (water, non-perishable food, first-aid kits, flashlights, batteries, hygiene items) plus built-in *Before* and *During* incident safety guides and checklists. Users can edit, delete, or reset sample data anytime from Settings.
- **Key dependencies (minimal):** `shared_preferences`, `intl` (date formatting).

---

## 4. Theme & Folder Structure

### Material 3 Theme (`Source-Code/lib/core/theme/`)

- **Seed color:** Calm, high-contrast deep teal (`#0F766E`) using `ColorScheme.fromSeed` for both **Light** and **Dark** themes (`useMaterial3: true`).
- **Semantic status colors** (accessible contrast in light and dark modes):
  - Ready / OK: Emerald (`#15803D`)
  - Low / Expiring Soon: Amber (`#D97706`)
  - Out of Stock / Expired: Crimson (`#DC2626`)
- **Typography & spacing:** Rounded cards (`BorderRadius.circular(16)`), consistent 8/12/16/24 spacing grid, clear tabular numbers for quantities and thresholds, high-tap-target controls (≥ 48 dp) for use during stressful incidents.

### Planned `Source-Code/lib/` Structure

```text
Source-Code/lib/
├── main.dart
├── app.dart
├── core/
│   ├── theme/
│   │   ├── app_theme.dart
│   │   └── status_colors.dart
│   ├── constants/
│   │   └── app_constants.dart
│   └── utils/
│       ├── date_utils.dart
│       └── summary_formatter.dart
├── models/
│   ├── app_settings.dart
│   ├── inventory_log_entry.dart
│   ├── safety_guide.dart
│   └── supply_item.dart
├── data/
│   ├── seed_data.dart
│   ├── storage_repository.dart
│   ├── local_storage_repository.dart
│   └── stocka_controller.dart
├── screens/
│   ├── home_shell.dart
│   ├── status_screen.dart
│   ├── status_summary_screen.dart
│   ├── inventory_screen.dart
│   ├── item_detail_screen.dart
│   ├── item_form_screen.dart
│   ├── guidance_screen.dart
│   ├── guide_detail_screen.dart
│   └── activity_screen.dart
└── widgets/
    ├── empty_state_view.dart
    ├── metric_card.dart
    ├── settings_sheet.dart
    ├── status_badge.dart
    └── supply_item_card.dart
```

Planned tests mirror this under `Source-Code/test/`:
- `models_test.dart` (status computation, JSON round-trip)
- `controller_test.dart` (CRUD, stock adjustments, activity logging, checklist toggles, persistence)
- `summary_formatter_test.dart` (plain-text status report formatting)
- `widget_test.dart` (navigation tabs, search/filter, add/edit form validation, theme switching)

---

## 5. Milestones & Screenshot Schedule

Each milestone is one working, verified, commit-ready increment (2 commits per checkpoint via `commit-progression-changelog-builder`: primary commit + `docs(changelog)` commit).

| Milestone | Delivers | Screenshot (`assets/screenshots/`) |
|---|---|---|
| **M1 — Shell, Theme & Models** | Material 3 light/dark theme, semantic status colors, 4-tab `NavigationBar` (`HomeShell`), core models, and storage repository interface with stub screens compiling cleanly. | `01-app-shell.png` |
| **M2 — Persistence & Inventory List** | `LocalStorageRepository` (`shared_preferences`), seed data, `StockaController`, and functional `InventoryScreen` with search, category filter chips, status filter, and status badges. | `02-inventory-list.png` |
| **M3 — Item CRUD & Quick Adjust** | `ItemFormScreen` (create/edit with validation), delete confirmation, `ItemDetailScreen` with `+`/`−` stock adjustments, expiry warnings, and per-item history. | `03-add-edit-item.png` |
| **M4 — Status Dashboard & Summary** | `StatusScreen` with readiness overview, stock health metrics, low/expiring alert cards, and `StatusSummaryScreen` with copyable plain-text current status report. | `04-status-dashboard.png` |
| **M5 — Safety Guidance & Checklists** | `GuidanceScreen` (*Before* / *During* incident segmented toggle) and `GuideDetailScreen` with essential safety tips and persistent interactive response checklists. | `05-safety-guidance.png` |
| **M6 — Activity Log, Settings & Polish** | `ActivityScreen` chronological update log with action filters, `SettingsSheet` (theme toggle, reset sample data/checklists), empty-state/dark-mode polish, and expanded unit/widget tests. | `06-activity-and-dark.png` |

### Target Commit Plan (Step 1 – Step 5)

| Checkpoint | Commits (2 per checkpoint) |
|---|---|
| Step 1 — Audit baseline | 2 |
| Step 2 — `IMPLEMENTATION_PLAN.md` | 2 |
| Step 3 — Skeleton & first push | 2 |
| M1 … M6 (6 milestones) | 12 |
| Step 5 — Final verified state | 2 |
| **Total** | **20** |

---

## 6. Verification at Each Milestone

Before asking to commit any milestone:
1. Run `flutter analyze` from `Source-Code/` → must report **0 errors**.
2. Run `flutter test` from `Source-Code/` → all unit and widget tests must **pass**.
3. Launch the app in Chrome (`flutter run -d chrome --web-port=8080`) and capture the milestone's real screenshot to `assets/screenshots/NN-short-name.png` (or record `"screenshot not captured"` if capture fails — never fabricate).
4. Paste real command output and ask `"Commit these files?"` with a suggested commit message.

---

## 7. Risks & Open Questions

### Risks / Current Blockers (from Step 1 Audit)
1. **Missing toolchain:** `flutter`, `python`, and `adb` were not found on `PATH` during Step 1.
   - `flutter` is required for Step 3 (`flutter create`), Step 4 (analyze, test, Chrome screenshots), and Step 5 (APK/AAB release builds).
   - `adb` is only needed for deploying/testing on a physical Android device or emulator (Chrome web preview works without it).
   - `python` is required to run `setup/.agents/skills/commit-progression-changelog-builder/scripts/update_changelog.py` (otherwise `CHANGELOG.md` can be updated manually following `SKILL.md` format).
2. **Nested Git repo:** Both `c:\Users\KPRCAS\Desktop\mobile application` (empty `.git`) and `test-application/` (active repo with `origin`) contain `.git` directories. All Git operations for Stocka should run strictly inside `test-application/`.
3. **Keylogger not yet producing logs:** `setup/keylogger/Windows/logs/` contains only `.gitkeep`. Step 5 will check `setup\keylogger\Windows\check.ps1`; building `klog_main.exe` requires Visual Studio's *Desktop development with C++* workload.
4. **PowerShell execution policy:** Running `opencode` directly fails (`opencode.ps1` blocked); use `opencode.cmd` instead.
5. **Screenshot capture reliability:** Full-screen capture depends on Chrome staying maximized and focused on the primary monitor; if blocked or headless, report `"screenshot not captured"`.

### Open Questions
1. **Package ID:** Is `com.example.stocka` acceptable, or do you want a custom reverse-domain org ID?
2. **`PROMPT.md` cleanup:** Would you like to keep `PROMPT.md` as-is, or polish the minor typos in Statement/Outcome and fill in the `Template:` URL (`https://github.com/SOCS-Elite-WR-2027/Common-Template.git`)?
3. **Export format:** Is a copyable plain-text status summary sufficient for v1, or do you also want JSON/CSV export?
4. **Community sharing:** Should v1 stay strictly single-device offline-first (recommended), or are there plans for multi-device sync in a later version?
5. **Language:** English only for v1?
