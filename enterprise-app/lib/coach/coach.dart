import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../mastery.dart';

/// AQLLI MURABBIY - ilova o'quvchini kuzatib, o'zi moslashadi.
///
/// Har javob (shakl + to'g'ri/xato + kun) yoziladi. Shundan:
///  - qaysi shakl (tanlash, yozish, eshitish...) zaifligi aniqlanadi;
///  - oxirgi 7 kun aniqligi oldingi 7 kun bilan solishtiriladi (o'sish);
///  - qiyinlik pog'onasi (0 yengil, 1 o'rta, 2 qiyin) javoblarga qarab
///    o'zi ko'tariladi yoki tushadi.
class CoachStore extends ChangeNotifier {
  CoachStore._();
  static final CoachStore instance = CoachStore._();

  static const _key = 'coach_v1';
  static const _keepDays = 28;

  /// kun (epoch-kun) -> shakl indeksi -> [jami, to'g'ri]
  final Map<int, Map<int, List<int>>> _days = {};
  bool _loaded = false;

  /// Oxirgi javoblar (1 = to'g'ri) - qiyinlik shu bo'yicha.
  final List<int> _recent = [];

  static int dayOf(int ms) => ms ~/ 86400000;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    _days.clear();
    _recent.clear();
    final raw = p.getString(_key);
    if (raw != null && raw.isNotEmpty) {
      try {
        final j = json.decode(raw) as Map<String, dynamic>;
        (j['d'] as Map).forEach((k, v) {
          _days[int.parse(k as String)] = {
            for (final e in (v as Map).entries)
              int.parse(e.key as String): [
                ((e.value as List)[0] as num).toInt(),
                ((e.value as List)[1] as num).toInt(),
              ],
          };
        });
        _recent.addAll(((j['r'] as List?) ?? []).map((e) => (e as num).toInt()));
      } catch (_) {
        _days.clear();
        _recent.clear();
      }
    }
    _loaded = true;
    notifyListeners();
  }

  /// MasteryStore.record chaqiradi.
  void note(AskFormat f, bool ok, {int? nowMs}) {
    final now = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    final d = dayOf(now);
    final slot = (_days.putIfAbsent(d, () => {})).putIfAbsent(f.index, () => [0, 0]);
    slot[0] += 1;
    if (ok) slot[1] += 1;
    _recent.add(ok ? 1 : 0);
    if (_recent.length > 40) _recent.removeAt(0);
    _days.removeWhere((k, _) => k < d - _keepDays);
    _save();
    notifyListeners();
  }

  Future<void> _save() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(
          _key,
          json.encode({
            'd': _days.map((k, v) => MapEntry('$k', v.map((a, b) => MapEntry('$a', b)))),
            'r': _recent,
          }));
    } catch (_) {}
  }

  Future<void> reset() async {
    _days.clear();
    _recent.clear();
    await _save();
    notifyListeners();
  }

  /// [from, to] kunlar oralig'ida (jami, to'g'ri).
  (int, int) _range(int fromDay, int toDay, {AskFormat? only}) {
    var t = 0, c = 0;
    _days.forEach((d, m) {
      if (d < fromDay || d > toDay) return;
      m.forEach((fi, v) {
        if (only != null && only.index != fi) return;
        t += v[0];
        c += v[1];
      });
    });
    return (t, c);
  }

  static int _today(int? nowMs) =>
      dayOf(nowMs ?? DateTime.now().millisecondsSinceEpoch);

  /// Oxirgi 7 kun aniqligi (0..1) yoki null (ma'lumot kam).
  double? accuracyThisWeek({int? nowMs}) {
    final t = _today(nowMs);
    final (n, c) = _range(t - 6, t);
    return n < 8 ? null : c / n;
  }

  double? accuracyLastWeek({int? nowMs}) {
    final t = _today(nowMs);
    final (n, c) = _range(t - 13, t - 7);
    return n < 8 ? null : c / n;
  }

  /// O'sish (foiz punkti) - ikkala hafta ma'lum bo'lsa.
  int? growthPoints({int? nowMs}) {
    final a = accuracyThisWeek(nowMs: nowMs), b = accuracyLastWeek(nowMs: nowMs);
    if (a == null || b == null) return null;
    return ((a - b) * 100).round();
  }

  int answersThisWeek({int? nowMs}) {
    final t = _today(nowMs);
    return _range(t - 6, t).$1;
  }

  /// Eng zaif shakl (kamida 6 ta javob, 28 kun ichida) va aniqligi.
  (AskFormat, double)? weakestFormat({int? nowMs}) {
    final t = _today(nowMs);
    (AskFormat, double)? worst;
    for (final f in AskFormat.values) {
      final (n, c) = _range(t - _keepDays, t, only: f);
      if (n < 6) continue;
      final a = c / n;
      if (worst == null || a < worst.$2) worst = (f, a);
    }
    if (worst != null && worst.$2 >= 0.85) return null;
    return worst;
  }

  /// Qiyinlik pog'onasi: oxirgi 40 javob bo'yicha 0/1/2.
  int get difficulty {
    if (_recent.length < 15) return 1;
    final a = _recent.reduce((x, y) => x + y) / _recent.length;
    if (a >= 0.9) return 2;
    if (a < 0.6) return 0;
    return 1;
  }

  static const difficultyNames = ['Yengil', "O'rtacha", 'Qiyin'];

  /// Savol shakllari: qiyin pog'onada ko'proq "o'zi yozish".
  ///
  /// Yengil: tanlash/yig'ish ko'p; qiyin: yozish va eshitib yozish.
  List<AskFormat> formatMix() {
    switch (difficulty) {
      case 0:
        return const [AskFormat.choice, AskFormat.choice, AskFormat.build];
      case 2:
        return const [AskFormat.produce, AskFormat.build, AskFormat.listen];
      default:
        return const [AskFormat.choice, AskFormat.build, AskFormat.produce];
    }
  }

  static String formatName(AskFormat f) => switch (f) {
        AskFormat.choice => 'variant tanlash',
        AskFormat.match => 'juftlarni moslash',
        AskFormat.cloze => "gapdagi bo'shliq",
        AskFormat.build => "harfdan yig'ish",
        AskFormat.listen => 'eshitib yozish',
        AskFormat.produce => "o'zi yozish",
        AskFormat.speak => 'talaffuz',
      };

  @visibleForTesting
  bool get loaded => _loaded;
}
