// Copyright (C) 2026 ChessSRS contributors
// SPDX-License-Identifier: GPL-3.0-or-later

import 'package:chess_srs/src/model/common/id.dart';
import 'package:chess_srs/src/model/study/study_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('StudyController keeps the options it was constructed with', () {
    const options = (id: StudyId('study-1'), initialChapter: null);
    final controller = StudyController(options);
    expect(controller.options, same(options));
  });

  test('StudyController keeps an initial chapter when given one', () {
    const chapterId = StudyChapterId('ch-1');
    const options = (id: StudyId('study-1'), initialChapter: chapterId);
    final controller = StudyController(options);
    expect(controller.options.initialChapter, same(chapterId));
  });
}
