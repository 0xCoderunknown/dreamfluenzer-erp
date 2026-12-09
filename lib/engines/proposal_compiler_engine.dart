import '../config/proposal_templates.dart';
import '../domain/app_enums.dart';
import '../models/creator_model.dart';
import '../models/proposal_model.dart';

class ProposalCompilerEngine {
  ProposalCompilerEngine._();

  /// Transforms raw form values into a database-ready [Proposal] state.
  static Proposal compile({
    required String proposalId,
    required String leadId,
    required ProposalType proposalType,
    required Set<String> selectedCreatorIds,
    required List<PitchAddOn> addOnsList,
    required double agencyFee,
    required String internalNotes,
    required Map<String, double> payoutOverrides,
    required Map<String, String> usageRightsByCreator,
    required Map<String, String> exclusivityByCreator,
    required Map<String, Map<DeliverableType, int>> deliverableSelections,
    required List<Creator> allRosterCreators,
    required ProposalStatus defaultStatus,
    required DateTime defaultCreatedAt,
  }) {
    final creatorMap = {for (final c in allRosterCreators) c.id: c};
    final creatorList = <ProposedCreator>[];

    for (final id in selectedCreatorIds) {
      final modelRef = creatorMap[id];
      if (modelRef == null) continue;

      final agreedPayout = payoutOverrides[id] ?? modelRef.baseRate;
      final usageRights =
          usageRightsByCreator[id] ??
          ProposalTextBlueprintManager.defaultUsageRights;
      final exclusivity =
          exclusivityByCreator[id] ??
          ProposalTextBlueprintManager.defaultExclusivity;

      final delList = <Deliverable>[];
      deliverableSelections[id]?.forEach((type, qty) {
        if (qty > 0) {
          delList.add(Deliverable(type: type, quantity: qty));
        }
      });

      creatorList.add(
        ProposedCreator(
          creatorId: id,
          name: modelRef.fullName,
          baseRate: agreedPayout,
          deliverables: delList,
          usageRightsDuration: usageRights,
          categoryExclusivity: exclusivity,
        ),
      );
    }

    return Proposal(
      id: proposalId,
      leadId: leadId,
      proposalType: proposalType,
      creators: creatorList,
      addOns: addOnsList,
      agencyFee: agencyFee,
      status: defaultStatus,
      createdAt: defaultCreatedAt,
      internalNotes: internalNotes,
    );
  }
}
