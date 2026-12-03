import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:enterprise_english/irregular/irr_data.dart';
import 'package:enterprise_english/irregular/irr_screen.dart';
import 'package:enterprise_english/main.dart' as app;
import 'package:enterprise_english/mastery.dart';
import 'package:enterprise_english/reward/reward_engine.dart';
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

  test("Noto'g'ri fe'llar mazmuni butun", () {
    final seen = <String>{};
    var n = 0;
    for (final f in kIrrFamilies) {
      expect(f.verbs.length, greaterThanOrEqualTo(6), reason: f.id);
      for (final v in f.verbs) {
        n++;
        expect(seen.add(v.v1), true, reason: 'takror: ${v.v1}');
        expect(v.uz.isNotEmpty && v.obj.isNotEmpty, true);
      }
    }
    expect(n, greaterThanOrEqualTo(55));
    expect(regularWrong('buy'), 'buyed');
    expect(regularWrong('study'), 'studied');
    expect(regularWrong('like'), 'liked');
  });

  for (final f in kIrrFamilies) {
    testWidgets('Oila ${f.id}: to\'liq o\'tiladi (320px), 3 yulduz', (t) async {
      t.view.physicalSize = const Size(320, 900);
      t.view.devicePixelRatio = 1.0;
      addTearDown(t.view.reset);
      await t.pumpWidget(MaterialApp(home: IrrLessonScreen(family: f)));
      await t.tap(find.textContaining('Tushunarli'));
      await t.pump();
      await t.tap(find.text('Mashq qilamiz!'));
      await t.pump();

      var guard = 0;
      while (find.text('Davom').evaluate().isEmpty == false ||
          find.text('Tekshirish').evaluate().isNotEmpty ||
          find.textContaining('KECHA').evaluate().isNotEmpty ||
          find.textContaining('HAVE bilan').evaluate().isNotEmpty) {
        if (guard++ > 60) fail('tugamadi');
        if (find.text('Tekshirish').evaluate().isNotEmpty) {
          // Tartib mashqi: savol matnidagi fe'lni topamiz.
          final v = f.verbs.firstWhere(
              (x) => find.textContaining('"${x.uz}"').evaluate().isNotEmpty);
          for (final w in [v.v1, v.v2, v.v3]) {
            // Bank oxirgi plitkasi doim bosiladigan (oldingilari xiralashadi).
            final c = find.text(w).last;
            await t.ensureVisible(c);
            await t.tap(c, warnIfMissed: false);
            await t.pump();
          }
          await t.tap(find.text('Tekshirish'));
        } else {
          final v = f.verbs.firstWhere((x) =>
              find.textContaining('${x.v1} (${x.uz})').evaluate().isNotEmpty);
          final isV2 = find.textContaining('KECHA').evaluate().isNotEmpty;
          await t.tap(find.text(isV2 ? v.v2 : v.v3).last);
        }
        await t.pump();
        await t.tap(find.text('Davom'));
        await t.pump();
      }
      expect(find.textContaining('Xatosiz'), findsOneWidget);
      expect(LabStore.instance.stars('irr_${f.id}'), 3);
    });
  }

  test("har bir fe'l shaklining o'qilishi bor", () {
    for (final f in kIrrFamilies) {
      for (final v in f.verbs) {
        for (var i = 0; i < 3; i++) {
          expect(v.pron(i), isNotEmpty, reason: '${v.v1} #$i');
        }
      }
    }
    final read = kIrrFamilies.first.verbs.firstWhere((v) => v.v1 == 'read');
    expect(read.pron(0), 'rid');
    expect(read.pron(1), 'red');
  });
}
