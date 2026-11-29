import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:enterprise_english/coach/coach.dart';
import 'package:enterprise_english/mastery.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await CoachStore.instance.reset();
  });

  test('Murabbiy: o\'sish, zaif shakl va qiyinlik o\'zi moslanadi', () {
    final c = CoachStore.instance;
    const day = 86400000;
    final now = 100 * day + 1000;
    expect(c.difficulty, 1); // ma'lumot kam
    // O'tgan hafta: 50%, bu hafta: 90%.
    for (var i = 0; i < 20; i++) {
      c.note(AskFormat.choice, i % 2 == 0, nowMs: now - 10 * day);
    }
    for (var i = 0; i < 20; i++) {
      c.note(AskFormat.choice, i % 10 != 0, nowMs: now);
    }
    expect(c.growthPoints(nowMs: now), 40);
    expect(c.difficulty, 1); // oxirgi 40 ta: ~70%
    for (var i = 0; i < 40; i++) {
      c.note(AskFormat.choice, true, nowMs: now);
    }
    expect(c.difficulty, 2);
    expect(c.formatMix().first, AskFormat.produce);
    for (var i = 0; i < 12; i++) {
      c.note(AskFormat.produce, false, nowMs: now);
    }
    expect(c.weakestFormat(nowMs: now)!.$1, AskFormat.produce);
    for (var i = 0; i < 40; i++) {
      c.note(AskFormat.choice, false, nowMs: now);
    }
    expect(c.difficulty, 0);
    expect(c.formatMix().first, AskFormat.choice);
  });
}
