import 'package:chess_srs/src/model/analysis/analysis_preferences.dart';
import 'package:chess_srs/src/model/analysis/common_analysis_prefs.dart';
import 'package:chess_srs/src/model/study/study_preferences.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CommonAnalysisPrefs interface', () {
    test('AnalysisPrefs satisfies the interface getters', () {
      const CommonAnalysisPrefs prefs = AnalysisPrefs.defaults;

      expect(prefs.showBestMoveArrow, isTrue);
      expect(prefs.showAnnotations, isTrue);
    });

    test('StudyPrefs satisfies the interface getters', () {
      const CommonAnalysisPrefs prefs = StudyPrefs.defaults;

      expect(prefs.showBestMoveArrow, isTrue);
      expect(prefs.showAnnotations, isTrue);
    });
  });
}
