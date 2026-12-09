import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../engines/revenue_engine.dart';
import '../models/campaign_model.dart';
import '../models/creator_model.dart';
import '../models/project_model.dart';
import '../providers/campaign_provider.dart';
import '../providers/creator_provider.dart';
import '../providers/project_provider.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/finance/ledger_widgets.dart';

class FinancialLedgerScreen extends StatelessWidget {
  const FinancialLedgerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // ─── FIX: Strong Type Selection (No dynamic) ───
    final allProjects = context.select<ProjectProvider, List<Project>>(
      (p) => p.projects,
    );
    final allCampaigns = context.select<CampaignProvider, List<Campaign>>(
      (p) => p.campaigns,
    );
    final allCreators = context.select<CreatorProvider, List<Creator>>(
      (c) => c.creators,
    );

    final ledger = RevenueEngine.calculateLedger(
      projects: allProjects,
      campaigns: allCampaigns,
      creators: allCreators,
    );

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 32),
            _buildSummaryGrid(ledger),
            const SizedBox(height: 32),
            LayoutBuilder(
              builder: (context, constraints) {
                final invoicesCol = _buildSectionColumn(
                  title: 'Pending Client Invoices',
                  emptyMsg: 'All clients are fully paid up. Great job!',
                  itemCount: ledger.pendingInvoices.length,
                  itemBuilder: (context, index) => LedgerInvoiceTile(
                    item: ledger.pendingInvoices[index],
                    onTap: () => _navigateToProject(
                      context,
                      ledger.pendingInvoices[index],
                    ),
                  ),
                );
                final payoutsCol = _buildSectionColumn(
                  title: 'Pending Creator Payouts',
                  emptyMsg: 'All creators have been paid.',
                  itemCount: ledger.pendingPayouts.length,
                  itemBuilder: (context, index) => LedgerPayoutTile(
                    item: ledger.pendingPayouts[index],
                    onTap: () => _navigateToProject(
                      context,
                      ledger.pendingPayouts[index],
                    ),
                  ),
                );

                if (constraints.maxWidth >= 900) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: invoicesCol),
                      const SizedBox(width: 24),
                      Expanded(child: payoutsCol),
                    ],
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    invoicesCol,
                    const SizedBox(height: 24),
                    payoutsCol,
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(
              Icons.account_balance_wallet_rounded,
              size: 32,
              color: AppTheme.primaryDark,
            ),
            SizedBox(width: 16),
            Text(
              'Financial Ledger',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Master overview of agency cash flow and creator payouts.',
          style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildSummaryGrid(LedgerMath ledger) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth > 900 ? 3 : 1;
        return GridView.count(
          crossAxisCount: cols,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: constraints.maxWidth > 900 ? 2.5 : 3.0,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            LedgerStatCard(
              label: 'Accounts Receivable',
              value: AppFormatters.inr(ledger.totalReceivables),
              icon: Icons.arrow_circle_down_rounded,
              color: Colors.orange,
              bgColor: Colors.orange.shade50,
            ),
            LedgerStatCard(
              label: 'Accounts Payable',
              value: AppFormatters.inr(ledger.totalPayables),
              icon: Icons.arrow_circle_up_rounded,
              color: AppTheme.primaryPurple,
              bgColor: AppTheme.primaryPurple.withValues(alpha: 0.1),
            ),
            LedgerStatCard(
              label: 'Projected Net Margin',
              value: AppFormatters.inr(ledger.projectedMargin),
              icon: Icons.account_balance_rounded,
              color: AppTheme.success,
              bgColor: Colors.green.shade50,
            ),
          ],
        );
      },
    );
  }

  Widget _buildSectionColumn({
    required String title,
    required String emptyMsg,
    required int itemCount,
    required IndexedWidgetBuilder itemBuilder,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryDark,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: itemCount == 0
              ? Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Text(
                    emptyMsg,
                    style: const TextStyle(color: Colors.grey),
                  ),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: itemCount,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: itemBuilder,
                ),
        ),
      ],
    );
  }

  void _navigateToProject(BuildContext context, Map<String, dynamic> item) {
    if (item['projectId'] != 'ORPHANED') {
      context.go('/projects/${item['projectId']}');
    }
  }
}
