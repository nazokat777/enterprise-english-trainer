import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:enterprise_english/blitz/blitz_screen.dart';
import 'package:enterprise_english/content.dart';
import 'package:enterprise_english/drill/drill_item.dart';
import 'package:enterprise_english/exam/exam.dart';
import 'package:enterprise_english/main.dart' as app;
import 'package:enterprise_english/mastery.dart';
import 'package:enterprise_english/reward/reward_engine.dart';
import 'package:enterprise_english/screens/homework/homework_flow.dart';
import 'package:enterprise_english/stats.dart';

/// "Bilmayman" tugmasi HAR test va o'yinda bor; imtihon yetarlicha uzun.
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

  final sources = [
    for (final p in const [
      ('cat', 'mushuk'),
      ('dog', 'it'),
      ('cow', 'sigir'),
      ('hen', 'tovuq'),
      ('goat', 'echki'),
      ('horse', 'ot'),
    ])
      DrillSource(itemId: 'w::${p.$1}', en: p.$1, uz: p.$2),
  ];

  testWidgets('Tezlik o\'yini: Bilmayman javobni ko\'rsatadi, so\'z oxirida chiqadi',
      (t) async {
    t.view.physicalSize = const Size(500, 1000);
    t.view.devicePixelRatio = 1.0;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
        home: BlitzScreen(sources: sources, label: 'T', recordKey: 'h1')));
    await t.pump();
    await t.tap(find.text('BOShLASh'));
    await t.pump();

    expect(find.text("Bilmayman - ko'rsat"), findsOneWidget);
    expect(find.text("O'tkazib yuborish"), findsOneWidget);

    await t.tap(find.text("Bilmayman - ko'rsat"));
    await t.pump();
    // Javob ko'rsatilayotganda tugma o'chiq (ikki marta bosilmasin).
    await t.pump(const Duration(milliseconds: 1700));
    // O'tkazish ham ishlaydi.
    await t.tap(find.text("O'tkazib yuborish"));
    await t.pump();

    await t.pump(const Duration(seconds: 61));
    expect(find.textContaining("Shu so'zlarni eslab qoling (1 ta)"),
        findsOneWidget);
    expect(find.text("Hammasini qiyin so'zlarimga qo'shish"), findsOneWidget);
    await t.pump(const Duration(seconds: 3));
  });

  Word w(String id, String en, String uz) => Word(
      id: id,
      en: en,
      uz: uz,
      example: '',
      module: 'M1',
      pos: 'n',
      phonetic: '',
      freq: 5.0);

  testWidgets('Uy vazifasi testi: har savolda Bilmayman va O\'tkazish bor',
      (t) async {
    t.view.physicalSize = const Size(500, 1200);
    t.view.devicePixelRatio = 1.0;
    addTearDown(t.view.reset);
    final words = [
      w('a', 'cat', 'mushuk'),
      w('b', 'dog', 'it'),
      w('c', 'cow', 'sigir'),
      w('d', 'hen', 'tovuq'),
      w('e', 'goat', 'echki'),
    ];
    const unit = Unit(
        id: 'u1',
        code: 'U1',
        title: 'T',
        module: 'M1',
        order: 1,
        isRevision: false,
        components: []);
    await t.pumpWidget(MaterialApp(
        home: HomeworkFlow(unit: unit, unitWords: words, levelWords: words)));
    await t.pump();
    expect(find.text("Bilmayman - ko'rsat"), findsOneWidget);
    await t.tap(find.text("Bilmayman - ko'rsat"));
    await t.pump();
    await t.pump(const Duration(milliseconds: 2000));
    // Keyingi savol chiqdi va unda ham tugma bor.
    expect(find.text("Bilmayman - ko'rsat"), findsOneWidget);
    await t.pump(const Duration(seconds: 3));
  });

  test('Imtihon avvalgidan ancha uzun', () {
    expect(ExamBuilder.unitWords, greaterThanOrEqualTo(30));
    expect(ExamBuilder.unitWords + ExamBuilder.unitGrammar +
            ExamBuilder.unitSentences,
        greaterThanOrEqualTo(50));
    expect(ExamBuilder.wordTarget(3), greaterThanOrEqualTo(24));
    expect(ExamBuilder.wordTarget(1), greaterThan(min(18, 17)));
  });
}
