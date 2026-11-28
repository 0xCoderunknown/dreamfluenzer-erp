import 'package:material_ui/material_ui.dart';

import '../../domain/app_enums.dart';

/// Top campaign brief card inside the proposal workspace.
class ProposalCampaignDetailsCard extends StatelessWidget {
  final ProposalType selectedProposalType;
  final TextEditingController locationCityController;
  final TextEditingController customObjectiveController;
  final ValueChanged<ProposalType> onProposalTypeChanged;

  const ProposalCampaignDetailsCard({
    super.key,
    required this.selectedProposalType,
    required this.locationCityController,
    required this.customObjectiveController,
    required this.onProposalTypeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'CAMPAIGN DETAILS',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<ProposalType>(
                    initialValue: selectedProposalType,
                    decoration: const InputDecoration(
                      labelText: 'Campaign Type',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                    items: ProposalType.values.map((t) {
                      return DropdownMenuItem(
                        value: t,
                        child: Text(
                          t.value,
                          style: const TextStyle(fontSize: 13),
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) onProposalTypeChanged(val);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 1,
                  child: TextFormField(
                    controller: locationCityController,
                    decoration: const InputDecoration(
                      labelText: 'City',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: customObjectiveController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Campaign Objective',
                hintText: 'e.g. Get 300+ new customers to visit our store via Instagram Reels.',
                border: OutlineInputBorder(),
              ),
              style: const TextStyle(fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
