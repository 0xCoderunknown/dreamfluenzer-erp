import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/lead_model.dart';
import '../providers/lead_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/lead/lead_dialogs.dart';
import '../widgets/lead/lead_kanban_board.dart'; // Import our new widget

class LeadsScreen extends StatelessWidget {
  const LeadsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final leads = context.select<LeadProvider, List<Lead>>((p) => p.leads);

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Leads Dashboard',
              style: TextStyle(
                color: AppTheme.primaryDark,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(child: LeadKanbanBoard(leads: leads)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showDialog(
          context: context,
          builder: (_) => const AddEditLeadFormWindow(),
        ),
        icon: const Icon(Icons.add_chart_rounded),
        label: const Text('New Lead'),
        backgroundColor: AppTheme.primaryPurple,
      ),
    );
  }
}
