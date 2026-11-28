import 'package:dreamfluenzer_erp/domain/app_enums.dart';
import 'package:dreamfluenzer_erp/engines/revenue_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures/mock_factory.dart';

void main() {
  group('RevenueEngine — Invoice Calculations', () {
    test('Calculates invoice without GST (GST inclusive / false)', () {
      final project = MockFactory.dummyProject(
        id: 'p1',
        baseBudget: 100000,
        isGstExclusive: false,
        advanceReceived: 30000,
      );

      final math = RevenueEngine.calculateInvoice(project);

      expect(math.subtotal, 100000.0);
      expect(math.gstAmount, 0.0);
      expect(math.grandTotal, 100000.0);
      expect(math.advanceReceived, 30000.0);
      expect(math.balanceDue, 70000.0);
      expect(math.isPaid, isFalse);
    });

    test('Calculates invoice with 18% GST (GST exclusive / true)', () {
      final project = MockFactory.dummyProject(
        id: 'p2',
        baseBudget: 100000,
        isGstExclusive: true,
        advanceReceived: 118000,
      );

      final math = RevenueEngine.calculateInvoice(project);

      expect(math.subtotal, 100000.0);
      expect(math.gstAmount, 18000.0);
      expect(math.grandTotal, 118000.0);
      expect(math.advanceReceived, 118000.0);
      expect(math.balanceDue, 0.0);
      expect(math.isPaid, isTrue);
    });

    test('Calculates Retainer total contract value across multiple months', () {
      final project = MockFactory.dummyProject(
        id: 'p3',
        billingModel: BillingModel.retainer,
        durationMonths: 6,
        baseBudget: 50000,
        isGstExclusive: false,
        advanceReceived: 100000,
      );

      final math = RevenueEngine.calculateInvoice(project);

      expect(math.subtotal, 300000.0);
      expect(math.grandTotal, 300000.0);
      expect(math.balanceDue, 200000.0);
    });
  });

  group('RevenueEngine — Cashflow & Advance Pool Guard', () {
    test(
      'Calculates available advance pool subtracting other creator advances',
      () {
        final project = MockFactory.dummyProject(
          id: 'p1',
          isGstExclusive: false,
          advanceReceived: 50000,
        );

        final campaigns = [
          MockFactory.dummyCampaign(
            id: 'camp1',
            projectId: 'p1',
            assignedCreators: [
              MockFactory.dummyAssignedCreator(
                creatorId: 'c1',
                agreedPayout: 30000,
                advancePaid: 20000,
              ),
              MockFactory.dummyAssignedCreator(
                creatorId: 'c2',
                agreedPayout: 20000,
                advancePaid: 0,
              ),
            ],
          ),
        ];

        final pool = RevenueEngine.calculateAvailableAdvancePool(
          project,
          campaigns,
          'c2',
          'camp1',
        );

        expect(pool, 30000.0);
      },
    );

    test('Advance pool never returns negative values', () {
      final project = MockFactory.dummyProject(
        id: 'p1',
        isGstExclusive: false,
        advanceReceived: 10000,
      );

      final campaigns = [
        MockFactory.dummyCampaign(
          id: 'camp1',
          projectId: 'p1',
          assignedCreators: [
            MockFactory.dummyAssignedCreator(
              creatorId: 'c1',
              agreedPayout: 30000,
              advancePaid: 15000,
            ),
          ],
        ),
      ];

      final pool = RevenueEngine.calculateAvailableAdvancePool(
        project,
        campaigns,
        'c2',
        'camp1',
      );

      expect(pool, 0.0);
    });
  });

  group('RevenueEngine — Logistics & Barter GMV', () {
    test('Calculates distributed vs retained Barter GMV accurately', () {
      final project = MockFactory.dummyProject(
        id: 'p1',
        dealType: DealType.barter,
        baseBudget: 0,
        gmvBudget: 25000,
        isGstExclusive: false,
        advanceReceived: 0,
      );

      final campaigns = [
        MockFactory.dummyCampaign(
          id: 'camp1',
          projectId: 'p1',
          inventoryPool: [
            MockFactory.dummyInventory(
              id: 'inv1',
              itemName: 'Face Cream',
              totalQuantity: 10,
              gmvPerUnit: 2500,
            ),
          ],
          assignedCreators: [
            MockFactory.dummyAssignedCreator(
              creatorId: 'cr1',
              agreedPayout: 0,
              isPaid: true,
              allocatedItems: [
                MockFactory.dummyAllocatedItem(
                  inventoryId: 'inv1',
                  itemName: 'Face Cream',
                  quantity: 4, // 4 * 2500 = 10000
                ),
              ],
            ),
          ],
        ),
      ];

      final logistics = RevenueEngine.calculateProjectLogistics(
        project,
        campaigns,
      );

      expect(logistics.totalGmvBudget, 25000.0);
      expect(logistics.totalDistributedGmv, 10000.0);
      expect(logistics.retainedGmv, 15000.0);
    });
  });

  group('RevenueEngine — Master Ledger Aggregations', () {
    test('Calculates receivables, payables, margins and pending lists', () {
      final projects = [
        MockFactory.dummyProject(
          id: 'p1',
          baseBudget: 50000,
          isGstExclusive: false,
          advanceReceived: 20000, // Due: 30000
        ),
        MockFactory.dummyProject(
          id: 'p2',
          status: ProjectStatus.dropped, // Should be ignored
          baseBudget: 100000,
          isGstExclusive: false,
          advanceReceived: 0,
        ),
      ];

      final campaigns = [
        MockFactory.dummyCampaign(
          id: 'camp1',
          projectId: 'p1',
          expenses: 5000,
          assignedCreators: [
            MockFactory.dummyAssignedCreator(
              creatorId: 'cr1',
              agreedPayout: 15000,
              advancePaid: 5000,
              pipelineStatus: PipelineStatus.postedLive,
              isPaid: false, // Urgent payable: 10000
            ),
          ],
        ),
      ];

      final creators = [MockFactory.dummyCreator(id: 'cr1', baseRate: 15000)];

      final ledger = RevenueEngine.calculateLedger(
        projects: projects,
        campaigns: campaigns,
        creators: creators,
      );

      expect(ledger.totalReceivables, 30000.0);
      expect(ledger.totalPayables, 15000.0);
      // Margin = 50000 (effectiveBudget) - 5000 (expenses) - 15000 (agreedPayout) = 30000
      expect(ledger.projectedMargin, 30000.0);
      expect(ledger.pendingInvoices.length, 1);
      expect(ledger.pendingPayouts.length, 1);
      expect(ledger.pendingPayouts.first['isUrgent'], isTrue);
    });

    test('Margin excludes GST on GST-exclusive projects', () {
      final project = MockFactory.dummyProject(
        id: 'p1',
        baseBudget: 100000.0,
        isGstExclusive: true, // 18% GST added to invoice = 118,000
        advanceReceived: 50000.0,
      );

      final invoice = RevenueEngine.calculateInvoice(project);
      expect(invoice.subtotal, equals(100000.0));
      expect(invoice.gstAmount, equals(18000.0));
      expect(invoice.grandTotal, equals(118000.0));

      final campaign = MockFactory.dummyCampaign(
        id: 'camp1',
        projectId: 'p1',
        expenses: 10000.0,
        assignedCreators: [
          MockFactory.dummyAssignedCreator(
            creatorId: 'cr1',
            agreedPayout: 40000.0,
            advancePaid: 10000.0,
            pipelineStatus: PipelineStatus.postedLive,
            isPaid: true,
          ),
        ],
      );

      expect(RevenueEngine.totalCampaignCosts([campaign]), equals(50000.0));
      expect(
        RevenueEngine.operatingMargin(project, [campaign]),
        equals(50000.0),
      );
      expect(
        RevenueEngine.operatingMarginPct(project, [campaign]),
        equals(50.0),
      );

      final creator = MockFactory.dummyCreator(id: 'cr1', baseRate: 40000);
      final ledger = RevenueEngine.calculateLedger(
        projects: [project],
        campaigns: [campaign],
        creators: [creator],
      );
      expect(ledger.projectedMargin, equals(50000.0));
    });
  });
}
