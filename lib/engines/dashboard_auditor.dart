import '../domain/app_enums.dart';
import '../engines/revenue_engine.dart';
import '../models/campaign_model.dart';
import '../models/creator_model.dart';
import '../models/project_model.dart';
import '../utils/formatters.dart';

/// Semantic action category emitted by [DashboardAuditor].
/// Presentation layers map each kind to its icon and color token.
enum DashboardActionKind {
  overdueProject,
  traineePayout,
  creatorPayout,
  sandboxBlocked,
  lateContent,
  reviewNeeded,
  shipInventory,
  retrieveInventory,
}

class DashboardAction {
  final DashboardActionKind kind;
  final String title;
  final String subtitle;
  final String targetRoute;

  const DashboardAction({
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.targetRoute,
  });
}

class DashboardAuditor {
  final int activeCreatorsCount;
  final List<Project> liveProjects;
  final double pendingClientDues;
  final double pendingCreatorPayouts;
  final int stuckClientAssetsCount;

  final List<DashboardAction> financialActions;
  final List<DashboardAction> logisticsActions;
  final List<DashboardAction> pipelineActions;

  const DashboardAuditor({
    required this.activeCreatorsCount,
    required this.liveProjects,
    required this.pendingClientDues,
    required this.pendingCreatorPayouts,
    required this.stuckClientAssetsCount,
    required this.financialActions,
    required this.logisticsActions,
    required this.pipelineActions,
  });

  static DashboardAuditor process(
    List<Project> projects,
    List<Campaign> campaigns,
    List<Creator> creators,
  ) {
    double clientDues = 0.0;
    double creatorDues = 0.0;
    int stuckClientAssetsCount = 0;

    final finActions = <DashboardAction>[];
    final logActions = <DashboardAction>[];
    final pipeActions = <DashboardAction>[];

    final today = DateTime.now();
    final projectMap = {for (final p in projects) p.id: p};
    final creatorMap = {for (final c in creators) c.id: c};

    // 1. Unified creator check: counts both active and training trials
    final activeCount = creators
        .where(
          (c) =>
              c.status == CreatorStatus.active ||
              c.status == CreatorStatus.trial,
        )
        .length;

    // 2. Active projects & overdue/client dues audit
    final live = <Project>[];
    for (final p in projects) {
      if (p.status == ProjectStatus.active) {
        live.add(p);
      }
      if (p.status == ProjectStatus.dropped ||
          p.status == ProjectStatus.archived) {
        continue;
      }

      if (p.dealType != DealType.prGift) {
        final invoice = RevenueEngine.calculateInvoice(p);
        if (!invoice.isPaid) clientDues += invoice.balanceDue;
      }

      if (p.isOverdue) {
        finActions.add(
          DashboardAction(
            kind: DashboardActionKind.overdueProject,
            title: 'Overdue Project: ${p.projectName}',
            subtitle:
                'Deadline was ${AppFormatters.shortDate.format(p.deadline)}',
            targetRoute: '/projects/${p.id}',
          ),
        );
      }
    }

    final loggedLogisticsKeys = <String>{};

    // 3. Campaigns processing (O(1) parent & creator lookups)
    for (final camp in campaigns) {
      final parent = projectMap[camp.projectId];
      if (parent == null ||
          parent.status == ProjectStatus.dropped ||
          parent.status == ProjectStatus.archived) {
        continue;
      }

      final poolMap = {for (final item in camp.inventoryPool) item.id: item};

      for (final ac in camp.assignedCreators) {
        if (ac.pipelineStatus == PipelineStatus.dropped) continue;

        final creator = creatorMap[ac.creatorId];
        final creatorName = creator?.fullName ?? ac.creatorName;
        final isTrainee = creator?.type == CreatorType.sandboxTrainee;

        if (ac.pipelineStatus == PipelineStatus.awaitingClientSignoff &&
            today.difference(ac.individualDeadline).inHours > 48) {
          stuckClientAssetsCount++;
        }

        // ─── TRIAGE 1: FINANCE ───
        if (!ac.isPaid && ac.agreedPayout > 0) {
          final netPending = (ac.agreedPayout - ac.advancePaid).clamp(
            0.0,
            double.infinity,
          );
          creatorDues += netPending;
          if (ac.pipelineStatus == PipelineStatus.postedLive ||
              parent.status == ProjectStatus.completed) {
            finActions.add(
              DashboardAction(
                kind: isTrainee
                    ? DashboardActionKind.traineePayout
                    : DashboardActionKind.creatorPayout,
                title: isTrainee
                    ? 'Disburse Trainee Stipend: $creatorName'
                    : 'Pay creator: $creatorName',
                subtitle:
                    '${AppFormatters.inr(netPending)} pending for ${camp.title}',
                targetRoute: '/projects/${parent.id}',
              ),
            );
          }
        }

        // ─── TRIAGE 2: PIPELINE & CONTENT PRODUCTION ───
        if (ac.pipelineStatus == PipelineStatus.draftRequested &&
            ac.individualDeadline.isBefore(today)) {
          pipeActions.add(
            DashboardAction(
              kind: isTrainee
                  ? DashboardActionKind.sandboxBlocked
                  : DashboardActionKind.lateContent,
              title: isTrainee
                  ? 'Sandbox Blocked: $creatorName'
                  : 'Late Content: $creatorName',
              subtitle: isTrainee
                  ? 'Training assignment pending for ${camp.title}'
                  : 'Past due for ${camp.title}',
              targetRoute: '/projects/${parent.id}',
            ),
          );
        }

        if (ac.pipelineStatus == PipelineStatus.reviewing) {
          pipeActions.add(
            DashboardAction(
              kind: DashboardActionKind.reviewNeeded,
              title: 'Review Needed: $creatorName',
              subtitle: 'Draft submitted for ${camp.title}',
              targetRoute: '/projects/${parent.id}',
            ),
          );
        }

        // ─── TRIAGE 3: LOGISTICS ───
        for (final item in ac.allocatedItems) {
          final logUniqueKey =
              '${camp.id}_${ac.creatorId}_${item.inventoryId}_${item.status.name}';
          if (!loggedLogisticsKeys.add(logUniqueKey)) continue;

          if (item.status == AllocationStatus.pending) {
            logActions.add(
              DashboardAction(
                kind: DashboardActionKind.shipInventory,
                title: 'Ship Item to $creatorName',
                subtitle:
                    '${item.quantity}x ${item.itemName} for ${camp.title}',
                targetRoute: '/projects/${parent.id}',
              ),
            );
          } else if (item.status == AllocationStatus.received) {
            final poolItem = poolMap[item.inventoryId];
            if (poolItem != null &&
                poolItem.isReturnable &&
                ac.pipelineStatus == PipelineStatus.postedLive) {
              logActions.add(
                DashboardAction(
                  kind: DashboardActionKind.retrieveInventory,
                  title: 'Retrieve Item: $creatorName',
                  subtitle: '${poolItem.itemName} must be returned to Office!',
                  targetRoute: '/projects/${parent.id}',
                ),
              );
            }
          }
        }
      }
    }

    return DashboardAuditor(
      activeCreatorsCount: activeCount,
      liveProjects: live,
      pendingClientDues: clientDues,
      pendingCreatorPayouts: creatorDues,
      stuckClientAssetsCount: stuckClientAssetsCount,
      financialActions: finActions,
      logisticsActions: logActions,
      pipelineActions: pipeActions,
    );
  }
}
