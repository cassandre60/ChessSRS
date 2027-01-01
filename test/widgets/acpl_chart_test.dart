import 'package:chess_srs/src/model/common/eval.dart';
import 'package:chess_srs/src/widgets/acpl_chart.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_provider_scope.dart';

/// No SPEC invariant names the presentation contract of AcplChart (SPEC.md has
/// no INV-xxx for the evaluation chart), so each test states the contract it
/// pins instead of citing an unrelated invariant id.
void main() {
  group('AcplChart', () {
    AcplChartParams params({
      required IList<ExternalEval> data,
      required void Function(int nodeIndex) onJumpToNode,
      int rootPly = 0,
      int currentNodePly = 1,
      bool isOnMainline = true,
    }) {
      return (
        acplChartData: data,
        division: null,
        rootPly: rootPly,
        currentNodePly: currentNodePly,
        isOnMainline: isOnMainline,
        onJumpToNode: onJumpToNode,
      );
    }

    testWidgets('renders a LineChart for evaluation data', (WidgetTester tester) async {
      final data = IList(const [
        ExternalEval(cp: 20, mate: null),
        ExternalEval(cp: -35, mate: null),
        ExternalEval(cp: 10, mate: null),
      ]);

      final app = await makeTestProviderScopeApp(
        tester,
        home: Scaffold(
          body: AcplChart(
            params: params(data: data, onJumpToNode: (_) {}),
          ),
        ),
      );
      await tester.pumpWidget(app);

      expect(find.byType(AcplChart), findsOneWidget);
      expect(find.byType(LineChart), findsOneWidget);
    });

    testWidgets('tapping the chart jumps to the nearest node index', (WidgetTester tester) async {
      final data = IList(const [
        ExternalEval(cp: 0, mate: null),
        ExternalEval(cp: 50, mate: null),
        ExternalEval(cp: -50, mate: null),
        ExternalEval(cp: 100, mate: null),
        ExternalEval(cp: -100, mate: null),
      ]);
      int? jumpedTo;

      final app = await makeTestProviderScopeApp(
        tester,
        home: Scaffold(
          body: AcplChart(
            params: params(
              data: data,
              onJumpToNode: (index) {
                jumpedTo = index;
              },
            ),
          ),
        ),
      );
      await tester.pumpWidget(app);

      // Tap near the right edge of the chart area to select the last node.
      final chartRect = tester.getRect(find.byType(LineChart));
      await tester.tapAt(Offset(chartRect.right - 2, chartRect.center.dy));
      await tester.pump();

      expect(jumpedTo, 4);
    });

    testWidgets('renders when the current node is off the mainline', (WidgetTester tester) async {
      final data = IList(const [
        ExternalEval(cp: 10, mate: null),
        ExternalEval(cp: 20, mate: null),
      ]);

      final app = await makeTestProviderScopeApp(
        tester,
        home: Scaffold(
          body: AcplChart(
            params: params(
              data: data,
              onJumpToNode: (_) {},
              isOnMainline: false,
              currentNodePly: 2,
            ),
          ),
        ),
      );
      await tester.pumpWidget(app);

      expect(find.byType(LineChart), findsOneWidget);
    });
  });
}
