import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:enterprise_english/main.dart' as app;
import 'package:enterprise_english/mastery.dart';
import 'package:enterprise_english/reward/reward_engine.dart';
import 'package:enterprise_english/sentence_lab/lab_data.dart';
import 'package:enterprise_english/sentence_lab/lab_screen.dart';
import 'package:enterprise_english/stats.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    app.progress = Progress();
    app.mastery = MasteryStore();
    app.rewards = RewardEngine();
    await Future.wait(
        [app.progress.load(), app.mastery.load(), app.rewards.load()]);
  });

  test('Ustaxona mazmuni butun', () {
    expect(kLabLessons.length, greaterThanOrEqualTo(10));
    for (final l in kLabLessons) {
      expect(l.sentences.length, greaterThanOrEqualTo(6), reason: l.id);
      expect(l.traps.length, 2, reason: l.id);
      for (final s in l.sentences) {
        expect(s.toks.length, greaterThanOrEqualTo(2), reason: s.en);
        expect(s.uz.isNotEmpty, true);
      }
      for (final t in l.traps) {
        expect(t.wrong != t.right, true);
      }
    }
  });

  testWidgets('Dars: hikoya -> formula -> gap yig\'ish -> 3 yulduz', (t) async {
    t.view.physicalSize = const Size(320, 900);
    t.view.devicePixelRatio = 1.0;
    addTearDown(t.view.reset);
    final lesson = kLabLessons[1]; // am/is/are
    await t.pumpWidget(MaterialApp(home: LabLessonScreen(lesson: lesson)));
    await t.tap(find.text('Tushunarli, davom'));
    await t.pump();
    await t.tap(find.text('Mashq qilamiz!'));
    await t.pump();

    var guard = 0;
    while ((find.text('Tekshirish').evaluate().isNotEmpty ||
            find.textContaining('Xatoni top').evaluate().isNotEmpty) &&
        guard++ < 30) {
      // Joriy savol: gap yoki tuzoq.
      if (find.textContaining('Xatoni top').evaluate().isNotEmpty) {
        final trap = lesson.traps.firstWhere((x) =>
            find.text(x.right).evaluate().isNotEmpty);
        await t.tap(find.text(trap.right));
      } else {
        final uz = lesson.sentences.firstWhere(
            (s) => find.text(s.uz).evaluate().isNotEmpty);
        for (final tok in uz.toks) {
          final f = find.text(tok.word);
          // Bankdagi (ustki javob maydonida emas) birinchi bo'sh plitka.
          await t.ensureVisible(f.last);
          await t.tap(f.last, warnIfMissed: false);
          await t.pump();
        }
        await t.tap(find.text('Tekshirish'));
      }
      await t.pump();
      await t.tap(find.text('Davom'));
      await t.pump();
    }
    expect(find.textContaining('Xatosiz'), findsOneWidget);
    expect(LabStore.instance.stars(lesson.id), 3);
  });
}
