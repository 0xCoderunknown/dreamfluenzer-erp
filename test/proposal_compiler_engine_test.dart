import 'package:dreamfluenzer_erp/config/proposal_templates.dart';
import 'package:dreamfluenzer_erp/domain/app_enums.dart';
import 'package:dreamfluenzer_erp/engines/proposal_compiler_engine.dart';
import 'package:dreamfluenzer_erp/models/proposal_model.dart';
import 'package:dreamfluenzer_erp/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures/mock_factory.dart';

void main() {
  group('ProposalCompilerEngine & AppFormatters', () {
    test(
      'Compiles selected creators, overrides, deliverables, and add-ons',
      () {
        final c1 = MockFactory.dummyCreator(
          id: 'c-1',
          fullName: 'Aarav',
          baseRate: 12000,
        );
        final c2 = MockFactory.dummyCreator(
          id: 'c-2',
          fullName: 'Diya',
          baseRate: 8000,
        );

        final proposal = ProposalCompilerEngine.compile(
          proposalId: 'prop-1',
          leadId: 'lead-1',
          proposalType: ProposalType.d2cPromotion,
          selectedCreatorIds: {'c-1'},
          addOnsList: const [
            PitchAddOn(
              id: 'add-1',
              creatorId: 'c-1',
              description: 'Raw Footage',
              price: 3000,
            ),
          ],
          agencyFee: 5000,
          internalNotes: 'Priority pitch',
          payoutOverrides: {'c-1': 15000},
          usageRightsByCreator: {'c-1': '60 Days'},
          exclusivityByCreator: const {},
          deliverableSelections: {
            'c-1': {DeliverableType.reel: 2, DeliverableType.story: 0},
          },
          allRosterCreators: [c1, c2],
          defaultStatus: ProposalStatus.draft,
          defaultCreatedAt: DateTime(2026, 11, 28),
        );

        expect(proposal.id, 'prop-1');
        expect(proposal.creators.length, 1);
        expect(proposal.creators.first.baseRate, 15000);
        expect(proposal.creators.first.usageRightsDuration, '60 Days');
        expect(
          proposal.creators.first.categoryExclusivity,
          ProposalTextBlueprintManager.defaultExclusivity,
        );
        expect(proposal.creators.first.deliverables.length, 1);
        expect(proposal.creators.first.deliverables.first.quantity, 2);
        expect(proposal.totalClientPrice, 23000); // 15000 + 3000 + 5000
      },
    );

    test('AppFormatters formats Indian currency and dates cleanly', () {
      expect(AppFormatters.inr(125000), '₹1,25,000');
      expect(AppFormatters.shortDate.format(DateTime(2026, 11, 28)), '28 Nov');
      expect(
        AppFormatters.mediumDate.format(DateTime(2026, 11, 28)),
        '28 Nov 2026',
      );
      expect(AppFormatters.initial(''), '?');
      expect(AppFormatters.initial('  rahul'), 'R');
      expect(AppFormatters.initials('  '), '?');
      expect(AppFormatters.initials('Acme  Corp'), 'AC');
    });
  });
}
