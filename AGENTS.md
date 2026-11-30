# DreamFluenzer ERP — AI Operating Constitution

> **100% AI-Developed & AI-Maintained.** The human user is the **Product Manager (PM)** (owns scope & approvals). Read this file first, then use [`SYSTEM_MAP.md`](SYSTEM_MAP.md) for direct file/symbol routing.

---

## 1. Non-Negotiable Invariants

1. **Twin Budget Principle:** Liquid cash (`baseBudget`, `effectiveBudget`, `advanceReceived`) and Barter GMV (`gmvBudget`, `distributedGmv`) are strictly isolated. **Never** sum cash and barter into a single total.
2. **Froyo Rules ([`lib/domain/froyo_rules.dart`](lib/domain/froyo_rules.dart)):**
   - **Archive Lock:** Never move a project to `ProjectStatus.completed` or archive if it has `0` campaigns, any creator in a non-terminal status (`draftRequested`, `reviewing`, `changesRequested`, `approvedByAgency`, `awaitingClientSignoff`), or any `postedLive` creator with `isPaid != true`.
   - **Advance Safety Net:** Creator advance payouts must never exceed client advance received minus other creator advances paid (`RevenueEngine.calculateAvailableAdvancePool`, `FroyoRules.validateAdvancePayment`).
3. **Atomic Mutations & Audit Log:** Multi-document writes must use Firestore `WriteBatch` or `Transaction`. Mutations altering creator money, assignment, or project status must log via [`AuditLoggerService`](lib/services/audit_logger_service.dart).
4. **Product Boundaries:** NOT a social media auto-scheduler, web-scraping influencer discovery tool, or employee HRMS/payroll system.
5. **Responsive Layout:**
   - **Desktop (1920×1080, `width >= 1100`):** Full-width split grid (`flex: 7` Pipeline/Ledger, `flex: 5` Creator Roster/Metrics); no artificial `maxWidth: 1200` caps.
   - **Laptop (1366×768 / 1536×864):** Compact vertical headers and 12–16px gaps so core tables stay above the fold.
   - **Mobile (390–430px):** Edge-to-edge with bottom nav/drawer, single AppBar, stacked KPI chips.
6. **Indian Date Format (`DD-MM-YYYY`):** All UI, exported reports, `CHANGELOG.md`, and docs must use `DD-MM-YYYY` (or `DD-MM-YY`). Never `YYYY-MM-DD` or `MM/DD/YYYY` in human-facing text.
7. **Credentials & Secrets:** Private credentials belong only in [`assets/config/config.json`](assets/config/config.json) (gitignored, optional locally). Open-source defaults belong in [`assets/config/config.demo.json`](assets/config/config.demo.json) and [`lib/config/agency_config.dart`](lib/config/agency_config.dart). Never hardcode keys, bank details, UPI IDs, or private URLs in Dart files.
8. **File Size & Legacy Policy:** Keep presentation files `< 500` lines (decompose into `lib/widgets/`). Target Flutter 3.50+ / Dart 3.14+ only—no backwards-compatibility shims, deprecated wrappers, or dead code.
9. **Doc Separation:** `README.md` (overview), `SYSTEM_MAP.md` (symbol/collection map), `CHANGELOG.md` (`## [Unreleased]` + `DD-MM-YYYY`), `docs/MASTER_BACKLOG.md` (unbuilt work only—never log completed items).
10. **Zero Autonomous Push/Deploy/Bump:** Never run `git push`, `firebase deploy`, or bump versions in `pubspec.yaml` / `CHANGELOG.md` / `README.md` unless explicitly commanded (`"push to git"`, `"push to hosting"`).

---

## 2. Tech Stack & Conventions

| Layer | Standard | Rule |
|---|---|---|
| **UI** | `package:material_ui/material_ui.dart` | Strictly `material_ui`. `package:flutter/material.dart` is forbidden. |
| **Domain / Engines** | Pure Dart (`lib/engines/`, `lib/domain/`) | Zero Flutter UI imports. All financial math and validation live here, never in `build()`. |
| **State** | Provider (`ChangeNotifierProvider`) | Strictly Provider; no Riverpod, Bloc, or ad-hoc globals. |
| **Firestore** | `lib/models/*.dart` + `SYSTEM_MAP.md` | Dart uses `camelCase`; Firestore keys use `snake_case`. Enums serialize via `enum.value` strings (never indices). Model changes must update `toMap()`, `fromMap()`, `copyWith()`, `SYSTEM_MAP.md`, [`test/fixtures/mock_factory.dart`](test/fixtures/mock_factory.dart), and pass `test/models_serialization_test.dart`. |
| **Routing** | `GoRouter` | Declarative routing with auth redirect guarding. |

---

## 3. AI Workflow, Verification & Token Efficiency

- **Token & Context Efficiency:**
  - Use [`SYSTEM_MAP.md`](SYSTEM_MAP.md) or targeted `rg` searches to locate symbols; read only needed line ranges—never dump or read whole large files unnecessarily.
  - Execute clear directives directly. Propose a brief plan first **only** when requirements or Firestore schema changes are ambiguous.
  - Run targeted tests during iteration; run the full gate once after final code edits. Skip Flutter runs on pure markdown/doc edits.
- **Verification Gate (after code/model/test changes):**
  - `flutter analyze` (0 errors, 0 warnings)
  - `flutter test` (100% passing)
  - `dart run tool/verify_invariants.dart`
- **Changelog:** Keep `CHANGELOG.md` under `## [Unreleased]` in `Added` → `Changed` → `Removed` → `Fixed` order (`DD-MM-YYYY`), using concise capability-level bullets.
