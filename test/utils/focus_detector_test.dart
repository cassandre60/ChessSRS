import 'package:chess_srs/src/utils/focus_detector.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:visibility_detector/visibility_detector.dart';

void main() {
  setUp(() {
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
  });

  testWidgets('fires visibility and focus callbacks on appear/disappear', (tester) async {
    var focusGained = 0;
    var focusRegained = 0;
    var focusLost = 0;
    var visibilityGained = 0;
    var visibilityRegained = 0;
    var visibilityLost = 0;

    Widget build({required bool visible}) {
      return Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: visible ? 100 : 0,
            height: visible ? 100 : 0,
            child: FocusDetector(
              onFocusGained: () => focusGained++,
              onFocusRegained: () => focusRegained++,
              onFocusLost: () => focusLost++,
              onVisibilityGained: () => visibilityGained++,
              onVisibilityRegained: () => visibilityRegained++,
              onVisibilityLost: () => visibilityLost++,
              child: const SizedBox.expand(),
            ),
          ),
        ),
      );
    }

    await tester.pumpWidget(build(visible: true));
    await tester.pump();

    expect(focusGained, 1);
    expect(visibilityGained, 1);
    expect(focusRegained, 0);
    expect(visibilityRegained, 0);
    expect(focusLost, 0);
    expect(visibilityLost, 0);

    await tester.pumpWidget(build(visible: false));
    await tester.pump();

    expect(focusLost, 1);
    expect(visibilityLost, 1);

    await tester.pumpWidget(build(visible: true));
    await tester.pump();

    expect(focusGained, 2);
    expect(visibilityGained, 2);
    expect(focusRegained, 1);
    expect(visibilityRegained, 1);
  });

  testWidgets('fires foreground callbacks on app lifecycle changes while visible', (tester) async {
    var focusGained = 0;
    var focusLost = 0;
    var foregroundGained = 0;
    var foregroundLost = 0;

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 100,
            height: 100,
            child: FocusDetector(
              onFocusGained: () => focusGained++,
              onFocusLost: () => focusLost++,
              onForegroundGained: () => foregroundGained++,
              onForegroundLost: () => foregroundLost++,
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(focusGained, 1);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    expect(focusLost, 1);
    expect(foregroundLost, 1);
    expect(foregroundGained, 0);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(focusGained, 2);
    expect(foregroundGained, 1);

    // Restore lifecycle to a neutral state for other tests.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  });
}
