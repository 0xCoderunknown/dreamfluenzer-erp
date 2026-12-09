import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/campaign_model.dart';
import '../models/project_model.dart';
import 'formatters.dart';

/// Builds and launches 1-tap WhatsApp deep links for creator briefs and payouts.
class WhatsAppHelper {
  WhatsAppHelper._();

  static Uri buildCreatorBriefUri({
    required Project project,
    required Campaign campaign,
    required AssignedCreator creator,
  }) {
    final deliverablesText = creator.deliverables.isEmpty
        ? 'Campaign deliverables'
        : creator.deliverables
              .map((d) => '${d.quantity}x ${d.type.value}')
              .join(', ');
    final deadline = AppFormatters.mediumDate.format(
      creator.individualDeadline,
    );
    final message =
        'Hi ${creator.creatorName}, brief for ${project.projectName} (${campaign.title}): '
        '$deliverablesText. Target deadline: $deadline.';
    return Uri.https('wa.me', '/', {'text': message});
  }

  static Uri buildPayoutUri({
    required Project project,
    required AssignedCreator creator,
  }) {
    final statusText = creator.isPaid
        ? 'Full settlement (${AppFormatters.inr(creator.agreedPayout)})'
        : 'Advance (${AppFormatters.inr(creator.advancePaid)})';
    final message =
        'Hi ${creator.creatorName}, $statusText for ${project.projectName} has been processed.';
    return Uri.https('wa.me', '/', {'text': message});
  }

  /// Launches synchronously on tap (no `await canLaunchUrl`) to avoid iOS Safari popup blocks.
  static Future<void> launch(Uri uri) async {
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('[WhatsAppHelper] Failed to launch $uri: $e');
    }
  }
}
