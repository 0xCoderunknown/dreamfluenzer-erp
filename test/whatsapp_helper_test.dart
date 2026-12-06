import 'package:dreamfluenzer_erp/domain/app_enums.dart';
import 'package:dreamfluenzer_erp/models/proposal_model.dart';
import 'package:dreamfluenzer_erp/utils/whatsapp_helper.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures/mock_factory.dart';

void main() {
  group('WhatsAppHelper', () {
    test('buildCreatorBriefUri encodes project, campaign, deliverables, and deadline', () {
      final project = MockFactory.dummyProject(projectName: 'Summer Glow');
      final campaign = MockFactory.dummyCampaign(title: 'Reels Wave 1');
      final creator = MockFactory.dummyAssignedCreator(
        creatorName: 'Riya',
        individualDeadline: DateTime(2026, 12, 15),
        deliverables: const [
          Deliverable(type: DeliverableType.reel, quantity: 2),
        ],
      );

      final uri = WhatsAppHelper.buildCreatorBriefUri(
        project: project,
        campaign: campaign,
        creator: creator,
      );

      expect(uri.host, 'wa.me');
      expect(uri.queryParameters['text'], contains('Riya'));
      expect(uri.queryParameters['text'], contains('Summer Glow'));
      expect(uri.queryParameters['text'], contains('2x Reel'));
      expect(uri.queryParameters['text'], contains('15 Dec 2026'));
    });

    test('buildPayoutUri formats settlement and advance messages', () {
      final project = MockFactory.dummyProject(projectName: 'Winter Drop');
      final paidCreator = MockFactory.dummyAssignedCreator(
        creatorName: 'Kabir',
        agreedPayout: 25000,
        isPaid: true,
      );

      final uri = WhatsAppHelper.buildPayoutUri(
        project: project,
        creator: paidCreator,
      );

      expect(uri.queryParameters['text'], contains('Kabir'));
      expect(
        uri.queryParameters['text'],
        contains('Full settlement (₹25,000)'),
      );
      expect(uri.queryParameters['text'], contains('Winter Drop'));
    });
  });
}
