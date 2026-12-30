import 'dart:convert';

import 'package:chess_srs/src/model/common/chess.dart';
import 'package:chess_srs/src/model/common/id.dart';
import 'package:chess_srs/src/model/engine/evaluation_preferences.dart';
import 'package:chess_srs/src/model/settings/preferences_storage.dart';
import 'package:chess_srs/src/model/study/study.dart';
import 'package:chess_srs/src/model/study/study_controller.dart';
import 'package:chess_srs/src/model/study/study_preferences.dart';
import 'package:chess_srs/src/model/study/study_repository.dart';
import 'package:chess_srs/src/model/user/user.dart';
import 'package:chess_srs/src/view/study/study_settings.dart';
import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../test_provider_scope.dart';

class MockStudyRepository extends Mock implements StudyRepository {}

const _testId = StudyId('test-id');

Study _makeStudy() {
  const chapter = StudyChapter(
    id: StudyChapterId('1'),
    setup: StudyChapterSetup(
      id: null,
      orientation: Side.white,
      variant: Variant.standard,
      fromFen: null,
    ),
    conceal: null,
    features: (computer: false, explorer: false),
    gamebook: false,
    practise: false,
  );
  return Study(
    id: _testId,
    name: '',
    liked: false,
    likes: 0,
    ownerId: null,
    features: (cloneable: false, sticky: false),
    topics: const IList.empty(),
    chapters: IList(const [StudyChapterMeta(id: StudyChapterId('1'), name: '', fen: null)]),
    chapter: chapter,
    members: IMap(const {
      UserId(''): StudyMember(
        user: LightUser(id: UserId(''), name: ''),
        role: '',
      ),
    }),
    hints: const IList.empty(),
    deviationComments: const IList.empty(),
  );
}

void main() {
  group('StudySettingsScreen', () {
    testWidgets('renders study settings when study is loaded', (WidgetTester tester) async {
      final mockRepository = MockStudyRepository();

      when(
        () => mockRepository.getStudy(id: _testId),
      ).thenAnswer((_) async => (_makeStudy(), null, '1. e4 e5'));

      const options = (id: _testId, initialChapter: null);

      final app = await makeTestProviderScopeApp(
        tester,
        home: Consumer(
          builder: (context, ref, _) {
            final async = ref.watch(studyControllerProvider(options));
            return async.when(
              data: (_) => const StudySettingsScreen(options),
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
            );
          },
        ),
        overrides: {
          studyRepositoryProvider: studyRepositoryProvider.overrideWith((ref) => mockRepository),
        },
        defaultPreferences: {
          PrefCategory.study.storageKey: jsonEncode(StudyPrefs.defaults.toJson()),
          PrefCategory.engineEvaluation.storageKey: jsonEncode(
            EngineEvaluationPrefState.defaults.copyWith(isEnabled: false).toJson(),
          ),
        },
      );
      await tester.pumpWidget(app);
      // Let the study controller load, then render the settings screen.
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text('DISPLAY'), findsOneWidget);
      expect(find.text('ANNOTATIONS'), findsOneWidget);
      expect(find.text('Show engine lines'), findsOneWidget);
      expect(find.text('Small board'), findsOneWidget);
    });
  });
}
