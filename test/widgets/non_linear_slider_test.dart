import 'package:chess_srs/src/widgets/non_linear_slider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('NonLinearSlider', () {
    testWidgets('renders current value label and slider index', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NonLinearSlider(
              value: 5,
              values: const [1, 2, 5, 10],
              labelBuilder: (v) => 'v:$v',
              onChangeEnd: (_) {},
            ),
          ),
        ),
      );

      final slider = tester.widget<Slider>(find.byType(Slider));
      expect(slider.value, 2.0); // index of 5 in [1,2,5,10]
      expect(slider.min, 0.0);
      expect(slider.max, 3.0);
      expect(slider.divisions, 3);
      expect(slider.label, 'v:5');
    });

    testWidgets('is disabled when onChangeEnd is null', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NonLinearSlider(value: 2, values: const [1, 2, 5], labelBuilder: (v) => '$v'),
          ),
        ),
      );

      final slider = tester.widget<Slider>(find.byType(Slider));
      expect(slider.onChanged, isNull);
    });

    testWidgets('calls onChange and onChangeEnd with selected value', (tester) async {
      num? changed;
      num? ended;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NonLinearSlider(
              value: 1,
              values: const [1, 2, 5, 10],
              labelBuilder: (v) => '$v',
              onChange: (v) => changed = v,
              onChangeEnd: (v) => ended = v,
            ),
          ),
        ),
      );

      final sliderFinder = find.byType(Slider);
      final slider = tester.widget<Slider>(sliderFinder);
      expect(slider.onChanged, isNotNull);

      // Invoke callbacks directly via the widget to avoid platform-specific
      // drag semantics of Slider.adaptive.
      slider.onChanged!(2.0); // index 2 => value 5
      await tester.pump();

      expect(changed, 5);

      final updatedSlider = tester.widget<Slider>(sliderFinder);
      expect(updatedSlider.value, 2.0);
      expect(updatedSlider.label, '5');

      updatedSlider.onChangeEnd!(2.0);
      expect(ended, 5);
    });
  });
}
