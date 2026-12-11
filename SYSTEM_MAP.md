# 🗺️ SYSTEM_MAP.md — AI Machine Index & Navigation Guide

> **Target Audience:** Autonomous AI coding agents maintaining DreamFluenzer ERP.  
> **Purpose:** Route common maintenance tasks to their owning modules, targeted tests, and verification command.

---

## 1. Directory & Architectural Topology

| Layer | Directory | Primary Role | Constraints |
| :--- | :--- | :--- | :--- |
| **Config** | [`lib/config/`](lib/config) | Safe agency defaults, runtime configuration, Firestore constants | Operators edit ignored `assets/config/config.json`; never commit private config. |
| **Domain** | [`lib/domain/`](lib/domain) | Pure enums & business invariants ([`FroyoRules`](lib/domain/froyo_rules.dart)) | Pure Dart. No Flutter or Firestore imports allowed. |
| **Engines** | [`lib/engines/`](lib/engines) | Financial, dashboard, proposal, and CRM computations | Pure Dart logic (zero Flutter UI imports); cover calculations and boundary cases with focused unit tests. |
| **Models** | [`lib/models/`](lib/models) | Immutable entity schemas (`toMap`, `fromMap`, `copyWith`) | Must pass roundtrip serialization tests. |
| **Services** | [`lib/services/`](lib/services) | External IO wrappers ([`FirestoreService`](lib/services/firestore_service.dart), [`AuditLoggerService`](lib/services/audit_logger_service.dart), [`lib/services/pdf/`](lib/services/pdf)) | Encapsulates Firestore queries & modular PDF builders (< 500 lines). |
| **Providers** | [`lib/providers/`](lib/providers) | Reactive `ChangeNotifier` state & Firestore batch writes | Manages Firestore subscriptions & atomic writes. |
| **Router** | [`lib/router/`](lib/router) | `GoRouter` configuration & auth redirect guard | Guard routes based on `AppAuthProvider.user`. |
| **Screens** | [`lib/screens/`](lib/screens) | Full-page responsive views | Kept slim. Delegates complex UI to widgets. |
| **Theme** | [`lib/theme/`](lib/theme) | Design tokens, color palette, responsive breakpoints | Single source of truth for colors and status colors. |
| **Utils** | [`lib/utils/`](lib/utils) | Pure formatters ([`AppFormatters`](lib/utils/formatters.dart)), [`WhatsAppHelper`](lib/utils/whatsapp_helper.dart), validators | Pure helper functions; reuse shared formatters instead of inline `NumberFormat`/`DateFormat`. |
| **Widgets** | [`lib/widgets/`](lib/widgets) | Modular presentation sub-components | Keep under 500 lines. Use existing barrels where available. |

---

## 2. Entity Model & Firestore Schema Routing

| Entity Class | File Path | Firestore Collection | Key Relationships / Fields |
| :--- | :--- | :--- | :--- |
| `Project` | [`lib/models/project_model.dart`](lib/models/project_model.dart) | `projects` | `client_id`, `deal_type` (`Cash`, `Barter`, `Hybrid`, `PR/Gift`), `billing_model`, `base_budget`, `gmv_budget`, `advance_received` |
| `Campaign` | [`lib/models/campaign_model.dart`](lib/models/campaign_model.dart) | `projects/{id}/campaigns` | `assigned_creators` (List), `inventory_pool` (Barter GMV items) |
| `Creator` | [`lib/models/creator_model.dart`](lib/models/creator_model.dart) | `creators` | `full_name`, `handle`, `base_rate`, `primary_category`, `upi_id` |
| `Client` | [`lib/models/client_model.dart`](lib/models/client_model.dart) | `clients` | `business_name`, `contact_name`, `contact_phone`, `email`, `tier` |
| `Lead` | [`lib/models/lead_model.dart`](lib/models/lead_model.dart) | `leads` | `business_name`, `contact_person`, `status`, `estimated_budget` |
| `Proposal` | [`lib/models/proposal_model.dart`](lib/models/proposal_model.dart) | `proposals` | `lead_id`, `creators`, `add_ons`, `agency_fee`, `total_client_price` |
| `LogEvent` | [`lib/models/log_event_model.dart`](lib/models/log_event_model.dart) | `projects/{id}/history`, `creators/{id}/history` | `type`, `action`, `timestamp`, `actor`, optional `amount` and `reason` |

---

## 3. Pure Engines & Business Logic Routing

| Engine | File Path | Primary Functions |
| :--- | :--- | :--- |
| `RevenueEngine` | [`lib/engines/revenue_engine.dart`](lib/engines/revenue_engine.dart) | `calculateInvoice()`, `calculateAvailableAdvancePool()`, `calculateProjectLogistics()`, `calculateLedger()`, `calculateProgress()`, `operatingMargin()` |
| `DashboardAuditor` | [`lib/engines/dashboard_auditor.dart`](lib/engines/dashboard_auditor.dart) | `process()` |
| `CrmAnalyticsEngine` | [`lib/engines/crm_analytics_engine.dart`](lib/engines/crm_analytics_engine.dart) | `getCampaignHistoryForCreator()`, `getLifetimeValueForCreator()`, `getActiveTasksForCreator()`, `getUpcomingTasksForCreator()` |
| `FroyoRules` | [`lib/domain/froyo_rules.dart`](lib/domain/froyo_rules.dart) | `canArchiveProject()` (Archive Lock), `validateAdvancePayment()` (Advance Safety Net) |
| `ProposalCompilerEngine` | [`lib/engines/proposal_compiler_engine.dart`](lib/engines/proposal_compiler_engine.dart) | `compile()` |

---

## 4. State Management Providers

| Provider | File Path | Injected Model & Scope |
| :--- | :--- | :--- |
| `ProjectProvider` | [`lib/providers/project_provider.dart`](lib/providers/project_provider.dart) | Streams active `projects` & lazy-loads archive. Enforces chunked atomic cascading delete. |
| `CampaignProvider` | [`lib/providers/campaign_provider.dart`](lib/providers/campaign_provider.dart) | Streams `campaigns` (`collectionGroup`), manages creator roster & inventory allocation. |
| `CreatorProvider` | [`lib/providers/creator_provider.dart`](lib/providers/creator_provider.dart) | Streams & filters `creators` by category, status, and pricing. |
| `ClientProvider` | [`lib/providers/client_provider.dart`](lib/providers/client_provider.dart) | Streams & searches `clients`, guards deletion against existing projects. |
| `LeadProvider` | [`lib/providers/lead_provider.dart`](lib/providers/lead_provider.dart) | Streams CRM leads pipeline, cascades proposal deletes on lead removal. |
| `ProposalProvider` | [`lib/providers/proposal_provider.dart`](lib/providers/proposal_provider.dart) | Saves, streams, and deletes pitch proposals. |

---

## 5. UI Widget Imports

Prefer these existing domain barrels where they cover the component. Do not assume every domain has a single `*_widgets.dart` barrel:

- **Project:** `project_widgets.dart` and `campaign_widgets.dart` contain the project and campaign UI; `project_dialogs.dart` exports project dialogs.
- **Creator:** `creator_dialogs.dart` exports creator forms and profile dialogs. There is no `creator_widgets.dart`.
- **Client:** `client_widgets.dart` contains client tables and components; `client_dialogs.dart` exports client dialogs.
- **Lead:** `lead_widgets.dart` contains lead components; `lead_dialogs.dart` exports lead dialogs.
- **Proposal:** `proposal_widgets.dart` exports proposal components.
- **Dashboard / Finance:** use `dashboard_widgets.dart`, `invoice_widgets.dart`, and `ledger_widgets.dart`.
- **Common:** `ui_kit.dart` exports shared UI components and the audit-log dialog.

---

## 6. Fast Verification Commands

```bash
# Single CI-equivalent gate: repository Dart formatting, presentation file sizes,
# source/config secret scan, analyzer, and the full test suite.
dart run tool/verify_invariants.dart
```
