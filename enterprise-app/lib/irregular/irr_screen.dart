import 'dart:math';

import 'package:flutter/material.dart';

import '../main.dart';
import '../mastery.dart';
import '../sentence_lab/lab_screen.dart' show LabStore;
import '../services/tts.dart';
import '../theme.dart';
import '../widgets/help_skip.dart';
import '../widgets/pressable3d.dart';
import 'irr_data.dart';

String _irrId(IrrFamily f) => 'irr_${f.id}';

/// Noto'g'ri fe'l uchun "adashtiruvchi" - oddiy fe'lga o'xshab -ED qo'shilgan.
String regularWrong(String v1) {
  if (v1.endsWith('e')) return '${v1}d';
  if (v1.length > 1 &&
      v1.endsWith('y') &&
      !'aeiou'.contains(v1[v1.length - 2])) {
    return '${v1.substring(0, v1.length - 1)}ied';
  }
  return '${v1}ed';
}

/// NOTO'G'RI FE'LLAR - bosh ro'yxat.
class IrregularVerbsScreen extends StatefulWidget {
  const IrregularVerbsScreen({super.key});

  @override
  State<IrregularVerbsScreen> createState() => _IrregularVerbsScreenState();
}

class _IrregularVerbsScreenState extends State<IrregularVerbsScreen> {
  @override
  void initState() {
    super.initState();
    LabStore.instance.load();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LabStore.instance,
      builder: (context, _) {
        final store = LabStore.instance;
        final total = kIrrFamilies.fold<int>(0, (a, f) => a + f.verbs.length);
        final next = kIrrFamilies.indexWhere((f) => store.stars(_irrId(f)) == 0);
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text("🧠 Noto'g'ri fe'llar",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            const SizedBox(height: 6),
            Text(
              "$total ta fe'lni tartibsiz yodlash qiyin. Shuning uchun ular "
              "${kIrrFamilies.length} ta O'XShASh OILAga bo'lingan - har "
              "oilaga bitta kulgili hikoya. Naqshni bilsangiz, fe'lni "
              "o'zingiz topasiz.",
              style: TextStyle(
                  fontSize: 13.5, height: 1.4, color: AppColors.muted(context)),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.brandPurple.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: const Text(
                "Har fe'lning 3 shakli bor: 1-shakl (hozir: buy), "
                "2-shakl (kecha: bought), 3-shakl (have bilan: bought).",
                style: TextStyle(fontSize: 13, height: 1.4),
              ),
            ),
            const SizedBox(height: 12),
            Text('Yulduzlar: ${[for (final f in kIrrFamilies) store.stars(_irrId(f))].fold<int>(0, (a, b) => a + b)} / ${kIrrFamilies.length * 3}',
                style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            for (var i = 0; i < kIrrFamilies.length; i++)
              _FamilyTile(
                n: i + 1,
                f: kIrrFamilies[i],
                stars: store.stars(_irrId(kIrrFamilies[i])),
                highlight: i == next,
              ),
          ],
        );
      },
    );
  }
}

class _FamilyTile extends StatelessWidget {
  final int n;
  final IrrFamily f;
  final int stars;
  final bool highlight;
  const _FamilyTile({
    required this.n,
    required this.f,
    required this.stars,
    required this.highlight,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Material(
          color: highlight
              ? AppColors.brandPurple.withValues(alpha: 0.10)
              : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => IrrLessonScreen(family: f)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Text(f.emoji, style: const TextStyle(fontSize: 30)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('$n. ${f.title}',
                            style: const TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 15)),
                        const SizedBox(height: 2),
                        Text(f.pattern,
                            style: TextStyle(
                                fontSize: 12.5,
                                color: AppColors.muted(context))),
                        Text("${f.verbs.length} ta fe'l",
                            style: TextStyle(
                                fontSize: 12, color: AppColors.muted(context))),
                        if (highlight)
                          const Text('Keyingi dars',
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.brandPurple)),
                      ],
                    ),
                  ),
                  Text(
                    [for (var i = 0; i < 3; i++) i < stars ? '⭐' : '☆'].join(),
                    style: const TextStyle(fontSize: 16),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

enum _Kind { v2, v3, order }

class _Q {
  final IrrVerb verb;
  final _Kind kind;
  _Q(this.verb, this.kind);
}

enum _Phase { story, verbs, quiz, done }

/// Bitta oila: hikoya -> fe'llar -> mashqlar -> yulduzlar.
class IrrLessonScreen extends StatefulWidget {
  final IrrFamily family;
  const IrrLessonScreen({super.key, required this.family});

  @override
  State<IrrLessonScreen> createState() => _IrrLessonScreenState();
}

class _IrrLessonScreenState extends State<IrrLessonScreen> {
  _Phase _phase = _Phase.story;
  late final List<_Q> _queue;
  int _total = 0;
  int _done = 0;
  int _mistakes = 0;

  List<String> _options = [];
  final List<String> _picked = []; // tartib mashqi
  bool? _ok;
  bool _revealed = false;
  String? _chosen;

  @override
  void initState() {
    super.initState();
    final f = widget.family;
    final rnd = Random(f.id.hashCode);
    final v2 = [for (final v in f.verbs) _Q(v, _Kind.v2)]..shuffle(rnd);
    final v3 = [for (final v in f.verbs) _Q(v, _Kind.v3)]..shuffle(rnd);
    final order = ([...f.verbs]..shuffle(rnd))
        .take(3)
        .map((v) => _Q(v, _Kind.order))
        .toList();
    final all = <_Q>[];
    for (var i = 0; i < v2.length; i++) {
      all.add(v2[i]);
      if (i.isOdd || i == v2.length - 1) {
        // Ikki V2 savoldan keyin bitta V3 (oraliq takror).
        final k = all.where((q) => q.kind == _Kind.v3).length;
        if (k < v3.length) all.add(v3[k]);
      }
    }
    all.addAll(v3.skip(all.where((q) => q.kind == _Kind.v3).length));
    all.addAll(order);
    _queue = all;
    _total = all.length;
    _prepare();
  }

  _Q get _cur => _queue.first;

  void _prepare() {
    _picked.clear();
    _ok = null;
    _revealed = false;
    _chosen = null;
    if (_queue.isEmpty) return;
    final q = _cur;
    final v = q.verb;
    final rnd = Random(v.v1.hashCode + _done * 7);
    switch (q.kind) {
      case _Kind.v2:
        _options = _opts(v, v.v2, rnd, [v.v3, regularWrong(v.v1)]);
        break;
      case _Kind.v3:
        _options = _opts(v, v.v3, rnd, [v.v2, v.v1, regularWrong(v.v1)]);
        break;
      case _Kind.order:
        _options = [v.v1, v.v2, v.v3]..shuffle(rnd);
        // Hammasi bir xil bo'lsa (cut-cut-cut) ham 3 ta plitka bor.
        break;
    }
  }

  List<String> _opts(IrrVerb v, String right, Random rnd, List<String> bad) {
    final out = <String>[right];
    for (final b in bad) {
      if (!out.contains(b) && out.length < 3) out.add(b);
    }
    // Yetmasa - boshqa fe'ldan.
    final pool = [
      for (final f in kIrrFamilies)
        for (final x in f.verbs) ...[x.v2, x.v3],
    ]..shuffle(rnd);
    for (final p in pool) {
      if (out.length >= 3) break;
      if (!out.contains(p)) out.add(p);
    }
    return out..shuffle(rnd);
  }

  void _record(IrrVerb v, bool ok, AskFormat f) {
    mastery.record('irr::${v.v1}', f, ok: ok, en: v.v1, uz: v.uz);
  }

  void _answer(String opt) {
    final q = _cur;
    final right = q.kind == _Kind.v2 ? q.verb.v2 : q.verb.v3;
    final ok = opt == right;
    setState(() {
      _chosen = opt;
      _ok = ok;
      if (!ok) _mistakes += 1;
    });
    _record(q.verb, ok, AskFormat.choice);
    Tts.instance.speak(right);
  }

  void _checkOrder() {
    final v = _cur.verb;
    final ok = _picked.length == 3 &&
        _picked[0] == v.v1 &&
        _picked[1] == v.v2 &&
        _picked[2] == v.v3;
    setState(() {
      _ok = ok;
      if (!ok) _mistakes += 1;
    });
    _record(v, ok, AskFormat.build);
    if (ok) Tts.instance.speak('${v.v1}, ${v.v2}, ${v.v3}');
  }

  void _help() {
    final v = _cur.verb;
    setState(() {
      _revealed = true;
      _ok = false;
      _mistakes += 1;
      if (_cur.kind != _Kind.order) {
        _chosen = _cur.kind == _Kind.v2 ? v.v2 : v.v3;
      }
    });
    _record(v, false, AskFormat.choice);
    Tts.instance.speak('${v.v1}, ${v.v2}, ${v.v3}');
  }

  void _next({bool requeue = false}) {
    setState(() {
      final e = _queue.removeAt(0);
      if (requeue) {
        _queue.add(e);
      } else {
        _done += 1;
      }
      if (_queue.isEmpty) {
        _phase = _Phase.done;
        LabStore.instance.record(_irrId(widget.family), _stars);
        progress.addXp(10 + _stars * 5);
      } else {
        _prepare();
      }
    });
  }

  int get _stars => _mistakes == 0 ? 3 : (_mistakes <= 3 ? 2 : 1);

  @override
  Widget build(BuildContext context) {
    final f = widget.family;
    return Scaffold(
      appBar: AppBar(
        title: Text('${f.emoji} ${f.title}'),
        bottom: _phase == _Phase.quiz
            ? PreferredSize(
                preferredSize: const Size.fromHeight(6),
                child: LinearProgressIndicator(
                    value: _total == 0 ? 0 : _done / _total, minHeight: 6),
              )
            : null,
      ),
      body: SafeArea(
        child: switch (_phase) {
          _Phase.story => _story(context),
          _Phase.verbs => _verbs(context),
          _Phase.quiz => _quiz(context),
          _Phase.done => _result(context),
        },
      ),
    );
  }

  Widget _scroll(List<Widget> kids, Widget bottom) => Column(
        children: [
          Expanded(
            child: ListView(padding: const EdgeInsets.all(16), children: kids),
          ),
          Padding(padding: const EdgeInsets.all(14), child: bottom),
        ],
      );

  Widget _btn(String text, VoidCallback? onTap,
          {Color color = AppColors.actionBlue}) =>
      SizedBox(
        width: double.infinity,
        child: Pressable3D(
          color: color,
          onPressed: onTap,
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Center(
            child: Text(text,
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 16)),
          ),
        ),
      );

  Widget _story(BuildContext context) {
    final f = widget.family;
    return _scroll([
      Center(child: Text(f.emoji, style: const TextStyle(fontSize: 64))),
      const SizedBox(height: 10),
      Text('1-qadam: Eslab qolish hikoyasi',
          style: TextStyle(
              fontWeight: FontWeight.w800, color: AppColors.muted(context))),
      const SizedBox(height: 8),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.brandPurple.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Text(f.story, style: const TextStyle(fontSize: 17, height: 1.5)),
      ),
      const SizedBox(height: 12),
      Text(
          "Hikoyani ko'z oldingizga keltiring va bir marta ovoz chiqarib "
          "o'qing - rasm va ovoz birga yodda qoladi.",
          style: TextStyle(fontSize: 12.5, color: AppColors.muted(context))),
    ], _btn('Tushunarli, fe\'llarni ko\'rsat',
        () => setState(() => _phase = _Phase.verbs)));
  }

  Widget _verbs(BuildContext context) {
    final f = widget.family;
    return _scroll([
      Text("2-qadam: Naqsh va fe'llar (bosing - ovoz)",
          style: TextStyle(
              fontWeight: FontWeight.w800, color: AppColors.muted(context))),
      const SizedBox(height: 8),
      Text(f.pattern,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
      const SizedBox(height: 12),
      for (final v in f.verbs)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            onTap: () => Tts.instance.speak('${v.v1}, ${v.v2}, ${v.v3}'),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: AppColors.muted(context)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(spacing: 8, runSpacing: 4, children: [
                    _form(v.v1, const Color(0xFF2563EB), v.pron(0)),
                    _form(v.v2, const Color(0xFFDC2626), v.pron(1)),
                    _form(v.v3, const Color(0xFF16A34A), v.pron(2)),
                  ]),
                  const SizedBox(height: 4),
                  Text('🔊 ${v.uz}${v.note.isEmpty ? '' : '  (${v.note})'}',
                      style: TextStyle(
                          fontSize: 12.5, color: AppColors.muted(context))),
                ],
              ),
            ),
          ),
        ),
      Text('Ko\'k - 1-shakl (hozir), qizil - 2-shakl (kecha), yashil - 3-shakl (have bilan).',
          style: TextStyle(fontSize: 12, color: AppColors.muted(context))),
    ], _btn('Mashq qilamiz!', () => setState(() => _phase = _Phase.quiz)));
  }

  Widget _form(String t, Color c, [String pron = '']) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: c.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: c, width: 1.5),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(t,
              style: TextStyle(
                  fontWeight: FontWeight.w800, fontSize: 17, color: c)),
          if (pron.isNotEmpty)
            Text(pron,
                style: TextStyle(
                    fontSize: 12.5, fontStyle: FontStyle.italic, color: c)),
        ]),
      );

  Widget _quiz(BuildContext context) {
    final q = _cur;
    final v = q.verb;
    final checked = _ok != null;
    final isOrder = q.kind == _Kind.order;
    final Widget main;
    if (isOrder) {
      main = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('"${v.uz}" fe\'lining 3 shaklini tartib bilan qo\'ying:',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text('1-shakl (hozir) > 2-shakl (kecha) > 3-shakl (have bilan)',
              style: TextStyle(fontSize: 12.5, color: AppColors.muted(context))),
          const SizedBox(height: 14),
          Container(
            constraints: const BoxConstraints(minHeight: 56),
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.muted(context))),
            ),
            child: Wrap(spacing: 6, runSpacing: 6, children: [
              for (var i = 0; i < _picked.length; i++)
                _chip(_picked[i],
                    onTap: checked
                        ? null
                        : () => setState(() => _picked.removeAt(i))),
            ]),
          ),
          const SizedBox(height: 14),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (var i = 0; i < _options.length; i++)
              _chip(_options[i],
                  dim: _used(i),
                  onTap: checked || _used(i)
                      ? null
                      : () => setState(() => _picked.add(_options[i]))),
          ]),
        ],
      );
    } else {
      final v2 = q.kind == _Kind.v2;
      main = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
              v2
                  ? "${v.v1} (${v.uz}) - KECHA (2-shakl):"
                  : "${v.v1} (${v.uz}) - HAVE bilan (3-shakl):",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          Text(v2 ? v.pastSentenceFixed : v.perfectSentence,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 14),
          for (final o in _options)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                onTap: checked ? null : () => _answer(o),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(
                      width: 2,
                      color: !checked
                          ? AppColors.muted(context)
                          : o == (v2 ? v.v2 : v.v3)
                              ? AppColors.success
                              : (o == _chosen
                                  ? AppColors.danger
                                  : AppColors.muted(context)),
                    ),
                  ),
                  child: Text(o,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w700)),
                ),
              ),
            ),
        ],
      );
    }
    return Column(
      children: [
        Expanded(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            main,
            if (checked) ...[
              const SizedBox(height: 14),
              _feedback(context, v),
            ],
          ]),
        ),
        if (!checked)
          HelpSkipBar(
            onHelp: _help,
            onSkip: () => _next(requeue: true),
            skipHint: 'savol oxirga suriladi',
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          child: checked
              ? _btn('Davom', () => _next(requeue: _ok != true),
                  color: _ok == true ? AppColors.success : AppColors.danger)
              : (isOrder
                  ? _btn('Tekshirish', _picked.length == 3 ? _checkOrder : null)
                  : const SizedBox.shrink()),
        ),
      ],
    );
  }

  bool _used(int i) {
    // Bir xil yozuvli plitkalar (cut, cut, cut) - nechtasi tanlangan.
    final w = _options[i];
    final usedCount = _picked.where((p) => p == w).length;
    final before = _options.sublist(0, i).where((o) => o == w).length;
    return before < usedCount;
  }

  Widget _chip(String t, {VoidCallback? onTap, bool dim = false}) => Opacity(
        opacity: dim ? 0.25 : 1,
        child: Material(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.muted(context), width: 1.5),
              ),
              child: Text(t,
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w700)),
            ),
          ),
        ),
      );

  Widget _feedback(BuildContext context, IrrVerb v) {
    final ok = _ok == true;
    final c = ok ? AppColors.success : AppColors.danger;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
              ok
                  ? "To'g'ri! 🎉"
                  : (_revealed
                      ? "Mana to'g'ri javob (keyin yana so'raymiz):"
                      : "To'g'ri javob:"),
              style: TextStyle(fontWeight: FontWeight.w900, color: c)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 4, children: [
            _form(v.v1, const Color(0xFF2563EB), v.pron(0)),
            _form(v.v2, const Color(0xFFDC2626), v.pron(1)),
            _form(v.v3, const Color(0xFF16A34A), v.pron(2)),
          ]),
          TextButton.icon(
            onPressed: () => Tts.instance.speak('${v.v1}, ${v.v2}, ${v.v3}'),
            icon: const Icon(Icons.volume_up_rounded),
            label: const Text('Eshitish'),
          ),
        ],
      ),
    );
  }

  Widget _result(BuildContext context) {
    final f = widget.family;
    final i = kIrrFamilies.indexWhere((x) => x.id == f.id);
    final next = i >= 0 && i + 1 < kIrrFamilies.length ? kIrrFamilies[i + 1] : null;
    return _scroll([
      const SizedBox(height: 20),
      Center(
        child: Text(
          [for (var k = 0; k < 3; k++) k < _stars ? '⭐' : '☆'].join(' '),
          style: const TextStyle(fontSize: 44),
        ),
      ),
      const SizedBox(height: 12),
      Center(
        child: Text(
          _stars == 3 ? 'Ajoyib! Xatosiz!' : _stars == 2 ? "Zo'r!" : 'Yaxshi boshlanish!',
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
        ),
      ),
      const SizedBox(height: 8),
      Center(
        child: Text('+${10 + _stars * 5} XP',
            style: const TextStyle(
                fontWeight: FontWeight.w800, color: AppColors.brandPurple)),
      ),
      const SizedBox(height: 18),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.brandPurple.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Text('${f.emoji} Eslab qoling: ${f.pattern}',
            style: const TextStyle(fontSize: 16, height: 1.4)),
      ),
      const SizedBox(height: 8),
      Text(
          _stars < 3
              ? "3 yulduz uchun qaytaring - takror eng yaxshi yodlash usuli."
              : 'Ertaga yana bir marta takrorlang - xotira mustahkamlanadi.',
          style: TextStyle(fontSize: 12.5, color: AppColors.muted(context))),
    ], Column(mainAxisSize: MainAxisSize.min, children: [
      if (next != null)
        _btn('Keyingi: ${next.title}', () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => IrrLessonScreen(family: next)),
          );
        }, color: AppColors.success),
      const SizedBox(height: 8),
      _btn('Ro\'yxatga qaytish', () => Navigator.pop(context)),
    ]));
  }
}

extension on IrrVerb {
  /// "Yesterday it ___" - kichik harf (I dan tashqari).
  String get pastSentenceFixed =>
      'Yesterday ${sub == 'I' ? sub : sub.toLowerCase()} ___ $obj.';
}
