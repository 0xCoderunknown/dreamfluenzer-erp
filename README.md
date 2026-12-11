# 🌌 DreamFluenzer ERP

> **Open-source, AI-maintained operational ERP for influencer marketing agencies.**

[![Flutter CI](https://github.com/0xCoderunknown/dreamfluenzer-erp/actions/workflows/flutter_ci.yml/badge.svg)](https://github.com/0xCoderunknown/dreamfluenzer-erp/actions/workflows/flutter_ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Flutter](https://img.shields.io/badge/Flutter-3.50+-blue?logo=flutter)](https://flutter.dev)

A Flutter Web-first ERP for managing the complete day-to-day lifecycle of a creator/influencer marketing agency: **Lead Kanban → Proposal & PDF Pitching → Projects, Campaigns & Barter Inventory → Creator Payouts, GST Invoices & Financial Ledgers**.

---

## ✨ End-to-End Agency Workflow

1. **Leads & Proposals:** Track brand leads across stages (`Identified → Pitched → Negotiating → Won/Lost`), compile creator deliverables + add-on fees in the Proposal Workspace, and export branded pitch PDFs.
2. **Projects & Nested Campaigns:** Convert won leads (or onboard clients directly) into **Cash**, **Barter**, **Hybrid**, or **PR/Gift** projects with **Twin Budget** isolation (liquid cash `baseBudget` is never summed with barter `gmvBudget`).
3. **Creator Pipeline & Barter Inventory:** Assign creators per campaign with individual deadlines, deliverables, barter product allocations (`inventoryPool` → `allocatedItems`), and 1-tap WhatsApp brief/payout dispatch.
4. **Froyo Rules & Financial Ledgers:** Enforce **Archive Lock** (no closing projects with in-flight deliverables or unpaid `Posted Live` creators) and **Advance Safety Net** (creator advances capped by client advance pool), generate 18% GST invoices, and record an append-only audit log (`history`) on every financial or status mutation.

---

## 🚀 Getting Started

**Prerequisites:** Flutter `3.50+` (Dart `3.14+`), and a Firebase project with **Cloud Firestore** + **Firebase Auth** enabled.

```bash
# 1. Clone
git clone https://github.com/0xCoderunknown/dreamfluenzer-erp.git && cd dreamfluenzer-erp

# 2. Install dependencies
flutter pub get

# 3. Configure Firebase (pick one):
#    Option A — automatic (recommended):
dart pub global activate flutterfire_cli
flutterfire configure
#    Option B — manual: copy the template and fill in your Firebase keys
cp lib/firebase_options.dart.example lib/firebase_options.dart

# 4. Configure local agency settings (never commit config.json):
cp assets/config/config.demo.json assets/config/config.json

# 5. Run locally
flutter run -d chrome

# 6. Build for production (WebAssembly)
flutter build web --wasm
```

> **Self-Hosting Notes:**
> - **Demo vs. Auth Mode:** Set `"loginRequired": false` in `assets/config/config.json` to bypass the login gate during local evaluation, or `true` for Firebase Auth enforcement.
> - **Firestore Queries:** `CampaignProvider` queries `campaigns` via a Firestore `collectionGroup('campaigns')` stream, and `ProjectProvider` filters `projects` by `status`. Ensure your Firestore security rules and composite/collection-group indexes allow these queries in production.

---

## 🏗️ Architecture & Philosophy

Built on Clean Architecture with strict layer isolation:

```text
lib/
├── config/        # Safe defaults, runtime configuration & Firestore constants
├── domain/        # Pure domain invariants (FroyoRules, AppEnums)
├── engines/       # Pure Dart computation (RevenueEngine, DashboardAuditor, CRM, ProposalCompiler)
├── models/        # Immutable schemas & Firestore DTOs with copyWith
├── providers/     # Reactive state (ChangeNotifier) & atomic Firestore transactions
├── router/        # GoRouter navigation & auth guarding
├── screens/       # Top-level responsive views
├── services/      # I/O wrappers (Firestore, AuditLogger, PDF builders)
├── theme/         # Design tokens & status color resolvers
├── utils/         # Pure validators, AppFormatters & WhatsAppHelper
└── widgets/       # Reusable presentation components (< 500 lines)
```

### Key Invariants

* **Twin Budget Principle** — Liquid cash (`baseBudget`) and Barter GMV (`gmvBudget`) are parallel, strictly isolated ledgers. They are never summed.
* **Froyo Rules** (`lib/domain/froyo_rules.dart`) — Two non-negotiable financial guards:
  1. **Archive Lock:** A project cannot close if campaigns are empty, deliverables are in-flight, or `Posted Live` work is unpaid.
  2. **Advance Safety Net:** Creator advances cannot exceed the available client advance pool for that project.

### Tech Stack
| Layer | Technology |
|---|---|
| Framework | Flutter 3.50+ / Dart 3.14+ (web-first, Wasm-ready) |
| UI Library | `material_ui` (`package:material_ui/material_ui.dart`) |
| Backend | Firebase (Cloud Firestore & Auth) |
| State | Provider (`ChangeNotifier`) |
| Routing | GoRouter |
| PDF Generation | `pdf` + `printing` |

---

## ⚙️ Core Modules

| Module | File | Purpose |
|---|---|---|
| Value Engine | [`lib/engines/revenue_engine.dart`](lib/engines/revenue_engine.dart) | GST invoicing, advance pool guard, barter GMV, master ledger |
| Dashboard Auditor | [`lib/engines/dashboard_auditor.dart`](lib/engines/dashboard_auditor.dart) | Live triage actions (logistics, content, finance) |
| Proposal Compiler | [`lib/engines/proposal_compiler_engine.dart`](lib/engines/proposal_compiler_engine.dart) | Compiles creator deliverables & add-ons into proposals |
| CRM Analytics | [`lib/engines/crm_analytics_engine.dart`](lib/engines/crm_analytics_engine.dart) | Creator campaign history, LTV, and task metrics |
| Froyo Rules | [`lib/domain/froyo_rules.dart`](lib/domain/froyo_rules.dart) | Project archive lock + advance safety net |
| PDF Service | [`lib/services/pdf/pdf_service.dart`](lib/services/pdf/pdf_service.dart) | Pitch proposal & GST tax invoice PDF generation |
| Audit Logger | [`lib/services/audit_logger_service.dart`](lib/services/audit_logger_service.dart) | Immutable dual-log for every financial/status mutation |
| Utilities | [`lib/utils/formatters.dart`](lib/utils/formatters.dart) · [`whatsapp_helper.dart`](lib/utils/whatsapp_helper.dart) | Shared `en_IN` currency/date formatters & 1-tap WhatsApp links |

---

## 🔐 Credential System

Private credentials **never** touch the repository:

| File | Status | Purpose |
|---|---|---|
| `assets/config/config.json` | 🔴 gitignored | Your real Firebase keys + agency details |
| `assets/config/config.demo.json` | ✅ committed | Generic demo values for contributors |
| `lib/firebase_options.dart` | 🔴 gitignored | Generated by FlutterFire CLI |
| `lib/firebase_options.dart.example` | ✅ committed | Template for manual setup |

The app loads `assets/config/config.json` at runtime; if absent, it falls back to `assets/config/config.demo.json` (and throws a `StateError` if `config.json` is malformed). `lib/config/agency_config.dart` supplies safe defaults.

---

## 🤖 AI Maintenance & Quality Gate

This repository is designed for **100% AI-driven maintenance**. Agency operators manage deployment-specific values in their ignored local `assets/config/config.json`; AI maintainers own application code and follow [`AGENTS.md`](AGENTS.md) and [`SYSTEM_MAP.md`](SYSTEM_MAP.md).

Before submitting a change, run the CI-equivalent invariant gate:

```bash
dart run tool/verify_invariants.dart
```

It verifies Dart formatting, `< 500`-line presentation file limits, repository source/config/`.md` secret scans, `flutter analyze` (0 issues), and `flutter test` (100% passing).
