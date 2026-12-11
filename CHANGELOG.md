# Changelog

All notable changes to **DreamFluenzer ERP** are documented here in reverse chronological order.

- **Format:** Based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).
- **Date Standard:** All human-facing dates in Indian numerical standard (`DD-MM-YYYY`).

---

## [0.8.4] - 12-12-2026

### Changed
- **Provider & Audit Reliability**: Routed campaign transactions through `FirestoreService`, required `campaigns` on `completeProject` with archive cache invalidation, used Firestore auto-IDs in `AuditLoggerService` and `CreatorProvider`, and standardized `CloudFields` / `LogType.creator` / `PitchAddOn.creator_id` serialization.
- **Responsive & Config Consistency**: Made `AgencyConfig.defaultCity` dynamically configurable, replaced hardcoded mobile `AppBar` title with `AgencyConfig.portalTitle`, removed nested `LeadsScreen` `AppBar`, and added `< 900px` stacking layouts on `FinancialLedgerScreen` and `ProjectDetailsScreen`.
- **Router & Error Safety**: Added GoRouter `errorBuilder` fallback, guarded `/proposal_engine` `state.extra` parsing, surfaced malformed `config.json` structure errors, and wrapped `WhatsAppHelper.launch` and `ProposalEngineScreen` saves in `try/catch/finally`.
- **FOSS README & System Map Accuracy**: Overhauled `README.md` with end-to-end agency workflow, self-hosting Firestore/Auth notes, Wasm build instructions, and complete module links; converted `SYSTEM_MAP.md` to repo-relative GitHub links and accurate engine/model symbols.
- **Scoped Rebuild Selectors**: Switched `ClientsScreen`, `LeadsScreen`, `ProjectsScreen`, and `CreatorCard` from broad `context.watch` to `context.select`.

### Removed
- **Dead Code Cleanup**: Removed unused `DreamMetadataGrid` and `DreamGridMetaTile` widgets, unused PDF builder parameters, and redundant screen boilerplate.

### Fixed
- **Financial & Engine Accuracy**: Subtracted `advancePaid` from `RevenueEngine` and `DashboardAuditor` pending creator payout totals, excluded `dropped` creators from `totalCampaignCosts` and `getLifetimeValueForCreator`, and guarded `FroyoRules.validateAdvancePayment` against negative advances.
- **Data Loss & Memory Leaks**: Awaited `ExpandableCreatorCard` saves with error feedback, persisted `isLogisticsMode` status updates, allowed `ProjectDetailsScreen` to resolve archived projects, cleared stale `Proposal.copyWith` cached totals, cancelled `AppAuthProvider` auth stream subscription, and disposed dialog `TextEditingController`s.
- **PDF, Validation & Form Bugs**: Fixed guideline text truncation and unsupported `↳` glyph in PDF builders, fixed `Validators.validateInstagramHandle` `@` stripping, and resolved `leadName` when onboarding existing clients in `ProjectCreationWizard`.
- **Safe Avatar Initials & Archive Deep-Linking**: Guarded 7 avatar initial lookups against empty/multi-space names (`AppFormatters.initial` / `initials`), kept `_archivedProjects` in sync on project update/delete, and auto-loaded archived projects on direct `/projects/:id` refreshes.
- **Auth Fail-Closed Default & Static Typing**: Changed `AgencyConfig.loginRequired` default from `false` to `true` (explicitly `false` only in `config.demo.json`), replaced `as dynamic` enum parsing with `LabeledEnum`, and typed Firestore `DocumentReference` callbacks in `ProjectProvider` and `AuditLoggerService`.

---

## [0.8.3] - 06-12-2026

### Added
- **1-Tap WhatsApp Dispatch**: Added synchronous WhatsApp brief and payout confirmation deep links on creator assignment cards with unit test coverage.

### Changed
- **Responsive Mobile & Laptop UI**: Added a `< 900px` navigation drawer, `AppBar`, and `SafeArea` in `ShellScreen`, and clamped dialog heights for 720p/768p laptops.
- **Reliability & Hosting Readiness**: Scoped active project boot streams with on-demand archive loading, chunked cascading `WriteBatch` deletions (`<= 450` ops), added `viewport-fit=cover` and `firebase.json` cache-busting headers, and made malformed `config.json` fail loudly.
- **Docs & Backlog Cleanup**: Trimmed `docs/MASTER_BACKLOG.md` to scope and anti-goals.

### Removed
- **Dead Navigation**: Removed the disabled "Coming Soon" Analytics sidebar item.

### Fixed
- **iOS Safari External Links**: Removed `await canLaunchUrl` before `launchUrl` in creator profiles so external links aren't blocked by Mobile Safari's popup blocker.

---

## [0.8.2] - 28-11-2026

### Added
- **Shared Formatting Layer**: Centralized INR currency and Indian date formatters to eliminate per-build allocations across screens, widgets, and PDFs.
- **Modular Proposal Brief**: Extracted the campaign brief card from the proposal workspace to keep presentation screens slim and maintainable.

### Changed
- **Pure-Dart Engine Isolation**: Decoupled dashboard auditing and proposal compilation from UI controllers and Firestore I/O, making all domain engines 100% pure Dart.
- **Performance & Rebuild Scoping**: Pre-indexed campaign lookups by project, switched invoice and auditor scans to O(1) maps with scoped provider selectors, and verified WebAssembly (`--wasm`) builds.
- **Toolchain & Test Hygiene**: Aligned CI with Flutter `3.50.1`, updated AI governance and routing docs, migrated core engine/rule suites to `MockFactory`, added proposal compiler tests, and renamed the UI kit smoke test suite.

### Removed
- **Unused Dependencies & Scaffolding**: Removed unused `google_fonts` and stripped inline roadmap `TODO` comments in favor of the backlog.

### Fixed
- **Indian Currency Grouping**: Switched `AppFormatters.inrCurrency` to `en_IN` decimal grouping so Lakhs and Crores format accurately (`₹1,25,000`).

---

## [0.8.1] - 25-11-2026

### Changed
- **AI Governance & Documentation Alignment**: Standardized on 100% AI-maintained guardrails, `material_ui`, Flutter `3.50+` / Dart `3.14+`, `snake_case` Firestore keys, and `enum.value` serialization.
- **Test Suite Consolidation**: Merged unique GST-exclusive margin coverage into the revenue engine suite using shared mock fixtures.

### Removed
- **Redundant Docs & Duplicate Tests**: Removed `CONTRIBUTING.md`, `docs/SCHEMA_AND_MODELS.md`, and the duplicate rules/revenue test file.

### Fixed
- **Firestore Client Query Constant**: Aligned `clientId` constant casing (`client_id`) with project documents and wired it into client deletion checks.

---

## [0.8] — Foundation & Agency Operations Suite

### Added
- **Mission Control & Campaign Engine:**
  - Complete project lifecycle management: client onboarding, nested campaign workflows, and creator pipeline tracking (`draftRequested` → `reviewing` → `changesRequested` → `awaitingClientSignoff` → `postedLive` → `isPaid`).
  - Per-campaign barter inventory bay tracking product allocation, dispatch dates, and courier logistics (`inventoryPool`, `allocatedItems`).
  - Atomic batch transitions and project archiving guarded by domain verification rules.

- **Twin Budget Principle & Financial Ledgers:**
  - Parallel, strictly isolated dual ledgers distinguishing liquid cash (`baseBudget`, `effectiveBudget`, `advanceReceived`) from Barter GMV (`gmvBudget`, `distributedGmv`) to prevent cash-inventory mixing.
  - Master agency financial ledger tracking client receivables, creator payables, barter goods value, and net agency margins.

- **Froyo Rules Financial Safety System (`lib/domain/froyo_rules.dart`):**
  - **Archive Lock:** Blocks project completion or archiving if campaigns are missing, active creators are mid-pipeline, or live deliverables remain unpaid.
  - **Advance Safety Net:** Enforces that creator advance payouts can never exceed the received client advance pool for that project.

- **GST Invoicing & Computational Engines (`RevenueEngine`):**
  - Multi-mode GST invoice generation supporting inclusive and exclusive tax modes with line-item breakdowns.
  - Pure Dart computational engine calculating advance pools, distributed GMV, and net agency margins with zero UI coupling.

- **Proposal Compiler & Dynamic PDF Generation:**
  - Pitch proposal builder compiling campaign scope, creator rosters, deliverables, and commercial add-ons.
  - Vector PDF generator rendering branded cover pages, deliverable schedules, commercial milestones, and terms of service.
  - Consolidated procedural PDF design tokens (`PdfTheme`) and typography bundles (`PdfFontSet`).

- **Agency CRM & Creator Directory:**
  - Centralized creator directory with categorized niches, social handles, commercial rate cards, and payment identifiers (UPI/Bank).
  - Client CRM with tier classifications, project associations, and lifetime value tracking.
  - Interactive Lead Kanban pipeline supporting drag-and-drop stage transitions and one-tap conversion into active projects.

- **Immutable Operational Audit Logging (`AuditLoggerService`):**
  - Dual-log audit history (`projects/{id}/history` and `creators/{id}/history`) recording actor, action, timestamp, amount, and reason for all financial, status, and assignment mutations.

- **AI Architecture Constitution & Routing:**
  - Machine-readable architectural governance (`AGENTS.md`) and symbol/schema routing index (`SYSTEM_MAP.md`).
  - Structured backlog and operational roadmap (`docs/MASTER_BACKLOG.md`).

- **Dual-Tier Credential System:**
  - Runtime configuration loading private agency details from gitignored `assets/config/config.json` with seamless fallback to `assets/config/config.demo.json`.

### Changed / Modified
- **Presentation Layer Modularization & De-monolithing:**
  - Decomposed monolithic 1,600+ line campaign components into specialized sub-modules (`campaign_list.dart`, `campaign_panel.dart`, `expandable_creator_card.dart`).
  - Modularized dialogs across Creator (`creator_profile_dialog.dart`, `add_edit_creator_dialog.dart`), Project (`project_creation_wizard.dart`, `assign_creator_dialog.dart`, `add_campaign_dialog.dart`), and CRM (`client_profile_dialog.dart`, `lead_overview_dialog.dart`, `add_edit_lead_form_dialog.dart`).
  - Extracted proposal commercials panel into `proposal_commercials_sidebar.dart`, keeping screen sizes strictly under maintainability thresholds.
  - Modularized PDF proposal architecture into discrete layout engines (`pdf_proposal_builder.dart`, `pdf_proposal_sections.dart`, `pdf_proposal_creators.dart`).

- **Domain Engine Topology & Zero-Legacy Enforcement:**
  - Strictly isolated pure Dart business computation (`RevenueEngine`, `DashboardAuditor`, `ProposalCompilerEngine`, `CrmAnalyticsEngine`) from Flutter presentation and Firestore I/O.
  - Codified zero-legacy support policy across domain models and engines, eliminating deprecated schema fallbacks and obsolete backward-compatibility shims.

- **Dependency & Framework Modernization:**
  - Upgraded toolchain to modern Flutter (3.50+) and Dart (3.14+) dependencies.
  - Migrated core UI component tokens to `material_ui`.

### Removed
- **Monolithic Presentation Files:**
  - Removed multi-thousand line component files in favor of domain-scoped subdirectories and clean barrel exports (`project_widgets.dart`, `campaign_widgets.dart`, `proposal_widgets.dart`, `client_widgets.dart`, `lead_widgets.dart`).

- **Deprecated Data Shims:**
  - Stripped out unmaintained schema aliases and dead code branches in favor of strict, canonical Firestore DTO contracts.

### Fixed
- **Dual-Tier Credential & Secret Protection:**
  - Enforced strict Git exclusion for `lib/firebase_options.dart` and local agency credentials in `assets/config/config.json`.
  - Added template scaffolding (`lib/firebase_options.dart.example`, `assets/config/config.demo.json`) with runtime fallback to prevent credential leakage.

- **Cross-Domain Audit Dialog Leakage:**
  - Extracted operational audit log modals (`dream_audit_log_dialog.dart`) out of common UI kits to decouple business event logging from shared presentation widgets.
