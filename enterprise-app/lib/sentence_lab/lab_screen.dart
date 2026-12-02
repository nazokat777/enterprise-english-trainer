import 'dart:math';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../main.dart';
import '../services/tts.dart';
import '../theme.dart';
import '../widgets/help_skip.dart';
import '../widgets/pressable3d.dart';
import 'lab_data.dart';

/// Ustaxona yutuqlari: dars id -> yulduz (0..3). Qurilmada saqlanadi.
class LabStore extends ChangeNotifier {
  LabStore._();
  static final LabStore instance = LabStore._();
  static const _key = 'sentence_lab_stars';

  final Map<String, int> _stars = {};
  bool _loaded = false;

  int stars(String id) => _stars[id] ?? 0;
  int get total => _stars.values.fold(0, (a, b) => a + b);

  Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      _stars.clear();
      for (final e in p.getStringList(_key) ?? const <String>[]) {
        final i = e.lastIndexOf(':');
        if (i > 0) _stars[e.substring(0, i)] = int.tryParse(e.substring(i + 1)) ?? 0;
      }
    } catch (_) {}
    _loaded = true;
    notifyListeners();
  }

  Future<void> record(String id, int stars) async {
    if (stars <= (_stars[id] ?? 0)) return;
    _stars[id] = stars;
    notifyListeners();
    try {
      final p = await SharedPreferences.getInstance();
      await p.setStringList(
          _key, [for (final e in _stars.entries) '${e.key}:${e.value}']);
    } catch (_) {}
  }

  bool get loaded => _loaded;
}

/// GAP USTAXONASI - bosh ro'yxat (yo'l).
class SentenceLabScreen extends StatefulWidget {
  const SentenceLabScreen({super.key});

  @override
  State<SentenceLabScreen> createState() => _SentenceLabScreenState();
}

class _SentenceLabScreenState extends State<SentenceLabScreen> {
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
        final next = kLabLessons.indexWhere((l) => store.stars(l.id) == 0);
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('🧱 Gap ustaxonasi',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            const SizedBox(height: 6),
            Text(
              "Grammatikani yodlash shart emas. Har qoida - qisqa hikoya va "
              "rangli g'ishtchalar. Gapni o'zingiz qurasiz, xato qilsangiz "
              "ilova qayta so'raydi.",
              style: TextStyle(
                  fontSize: 13.5, height: 1.4, color: AppColors.muted(context)),
            ),
            const SizedBox(height: 10),
            Wrap(spacing: 6, runSpacing: 6, children: [
              for (final r in Role.values) _RoleChip(r.label, r.color),
            ]),
            const SizedBox(height: 14),
            Text('Yulduzlar: ${store.total} / ${kLabLessons.length * 3}',
                style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            for (var i = 0; i < kLabLessons.length; i++)
              _LessonTile(
                n: i + 1,
                lesson: kLabLessons[i],
                stars: store.stars(kLabLessons[i].id),
                highlight: i == next,
              ),
          ],
        );
      },
    );
  }
}

class _RoleChip extends StatelessWidget {
  final String text;
  final Color color;
  const _RoleChip(this.text, this.color);

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color, width: 1.2),
        ),
        child: Text(text,
            style: TextStyle(
                fontSize: 11, fontWeight: FontWeight.w800, color: color)),
      );
}

class _LessonTile extends StatelessWidget {
  final int n;
  final LabLesson lesson;
  final int stars;
  final bool highlight;
  const _LessonTile({
    required this.n,
    required this.lesson,
    required this.stars,
    required this.highlight,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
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
            MaterialPageRoute(builder: (_) => LabLessonScreen(lesson: lesson)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Text(lesson.emoji, style: const TextStyle(fontSize: 30)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('$n. ${lesson.title}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 15)),
                      const SizedBox(height: 2),
                      Text(lesson.promise,
                          style: TextStyle(
                              fontSize: 12.5,
                              color: AppColors.muted(context))),
                      if (highlight)
                        const Padding(
                          padding: EdgeInsets.only(top: 4),
                          child: Text('Keyingi dars',
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.brandPurple)),
                        ),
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
}

/// Rangli gap: har so'z o'z roli rangida.
class ColorSentence extends StatelessWidget {
  final LabSentence s;
  final bool big;
  const ColorSentence(this.s, {super.key, this.big = false});

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 5,
        runSpacing: 5,
        children: [
          for (final t in s.toks)
            Container(
              padding: EdgeInsets.symmetric(
                  horizontal: big ? 10 : 8, vertical: big ? 7 : 5),
              decoration: BoxDecoration(
                color: t.role.color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: t.role.color, width: 1.5),
              ),
              child: Text(t.word,
                  style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: big ? 17 : 15,
                      color: t.role.color)),
            ),
        ],
      );
}

class _Ex {
  final LabSentence? build;
  final LabTrap? trap;
  final bool flip;
  _Ex.build(this.build)
      : trap = null,
        flip = false;
  _Ex.trap(this.trap, this.flip) : build = null;
}

enum _Phase { story, formula, quiz, done }

/// Bitta dars: hikoya -> formula -> mashqlar -> yulduzlar.
class LabLessonScreen extends StatefulWidget {
  final LabLesson lesson;
  const LabLessonScreen({super.key, required this.lesson});

  @override
  State<LabLessonScreen> createState() => _LabLessonScreenState();
}

class _LabLessonScreenState extends State<LabLessonScreen> {
  _Phase _phase = _Phase.story;
  late final List<_Ex> _queue;
  int _total = 0;
  int _done = 0;
  int _mistakes = 0;

  // Joriy mashq holati.
  List<String> _tiles = [];
  final List<int> _picked = [];
  bool? _ok; // null = hali tekshirilmagan
  bool _revealed = false;
  int? _trapChoice;

  @override
  void initState() {
    super.initState();
    final l = widget.lesson;
    final rnd = Random(l.id.hashCode);
    final ex = <_Ex>[];
    for (var i = 0; i < l.sentences.length; i++) {
      ex.add(_Ex.build(l.sentences[i]));
      if (i == 2 && l.traps.isNotEmpty) ex.add(_Ex.trap(l.traps[0], rnd.nextBool()));
      if (i == 4 && l.traps.length > 1) ex.add(_Ex.trap(l.traps[1], rnd.nextBool()));
    }
    _queue = ex;
    _total = ex.length;
    _prepare();
  }

  _Ex get _cur => _queue.first;

  void _prepare() {
    _picked.clear();
    _ok = null;
    _revealed = false;
    _trapChoice = null;
    if (_queue.isEmpty) return;
    final b = _cur.build;
    if (b == null) return;
    final l = widget.lesson;
    final words = b.toks.map((t) => t.word).toList();
    final lower = words.map((w) => w.toLowerCase()).toSet();
    final pool = <String>{
      for (final s in l.sentences)
        for (final t in s.toks)
          if (!lower.contains(t.word.toLowerCase())) t.word,
    }.toList()
      ..sort();
    final rnd = Random(words.join().hashCode + _done);
    pool.shuffle(rnd);
    _tiles = [...words, ...pool.take(2)]..shuffle(rnd);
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
        _finish();
      } else {
        _prepare();
      }
    });
  }

  void _finish() {
    _phase = _Phase.done;
    final stars = _mistakes == 0 ? 3 : (_mistakes <= 2 ? 2 : 1);
    LabStore.instance.record(widget.lesson.id, stars);
    progress.addXp(10 + stars * 5);
  }

  int get _stars => _mistakes == 0 ? 3 : (_mistakes <= 2 ? 2 : 1);

  void _check() {
    final b = _cur.build!;
    final got = _picked.map((i) => _tiles[i]).join(' ').toLowerCase();
    final ok = got == b.en.toLowerCase();
    setState(() {
      _ok = ok;
      if (!ok) _mistakes += 1;
    });
    if (ok) Tts.instance.speak(b.speak);
  }

  void _help() {
    setState(() {
      _revealed = true;
      _ok = false;
      _mistakes += 1;
    });
    final b = _cur.build;
    if (b != null) Tts.instance.speak(b.speak);
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.lesson;
    return Scaffold(
      appBar: AppBar(
        title: Text('${l.emoji} ${l.title}'),
        bottom: _phase == _Phase.quiz
            ? PreferredSize(
                preferredSize: const Size.fromHeight(6),
                child: LinearProgressIndicator(
                    value: _total == 0 ? 0 : _done / _total, minHeight: 6),
              )
            : null,
      ),
      body: SafeArea(child: _body(context)),
    );
  }

  Widget _body(BuildContext context) {
    switch (_phase) {
      case _Phase.story:
        return _story(context);
      case _Phase.formula:
        return _formula(context);
      case _Phase.quiz:
        return _quiz(context);
      case _Phase.done:
        return _result(context);
    }
  }

  Widget _scroll(List<Widget> kids, Widget bottom) => Column(
        children: [
          Expanded(
            child: ListView(padding: const EdgeInsets.all(16), children: kids),
          ),
          Padding(padding: const EdgeInsets.all(14), child: bottom),
        ],
      );

  Widget _bigBtn(String text, VoidCallback? onTap,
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
    final l = widget.lesson;
    return _scroll([
      Center(child: Text(l.emoji, style: const TextStyle(fontSize: 64))),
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
        child: Text(l.story,
            style: const TextStyle(fontSize: 17, height: 1.5)),
      ),
      const SizedBox(height: 12),
      Text(
          "Rasmni ko'z oldingizga keltiring - xotira rasm va kulgili "
          "hikoyani qoidadan yaxshi eslaydi.",
          style: TextStyle(fontSize: 12.5, color: AppColors.muted(context))),
    ], _bigBtn('Tushunarli, davom', () => setState(() => _phase = _Phase.formula)));
  }

  Widget _formula(BuildContext context) {
    final l = widget.lesson;
    return _scroll([
      Text('2-qadam: Formula (ranglarni eslang)',
          style: TextStyle(
              fontWeight: FontWeight.w800, color: AppColors.muted(context))),
      const SizedBox(height: 10),
      for (final r in l.rules)
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text('• $r',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        ),
      const SizedBox(height: 10),
      Text("Misollar (bosing - ovoz chiqadi):",
          style: TextStyle(fontSize: 12.5, color: AppColors.muted(context))),
      const SizedBox(height: 6),
      for (final s in l.sentences.take(3))
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: InkWell(
            onTap: () => Tts.instance.speak(s.speak),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ColorSentence(s, big: true),
                const SizedBox(height: 3),
                Text('🔊 ${s.uz}',
                    style: TextStyle(
                        fontSize: 13, color: AppColors.muted(context))),
              ],
            ),
          ),
        ),
    ], _bigBtn('Mashq qilamiz!', () {
      setState(() => _phase = _Phase.quiz);
    }));
  }

  Widget _quiz(BuildContext context) {
    final e = _cur;
    return e.build != null ? _buildEx(context, e.build!) : _trapEx(context, e);
  }

  Widget _buildEx(BuildContext context, LabSentence s) {
    final checked = _ok != null;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('Inglizchaga o\'giring:',
                  style: TextStyle(color: AppColors.muted(context))),
              const SizedBox(height: 6),
              Text(s.uz,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 16),
              Container(
                constraints: const BoxConstraints(minHeight: 64),
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: AppColors.muted(context)),
                  ),
                ),
                child: Wrap(spacing: 6, runSpacing: 6, children: [
                  for (final i in _picked)
                    _Tile(_tiles[i],
                        onTap: checked ? null : () => setState(() => _picked.remove(i))),
                ]),
              ),
              const SizedBox(height: 16),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (var i = 0; i < _tiles.length; i++)
                  _Tile(_tiles[i],
                      dim: _picked.contains(i),
                      onTap: checked || _picked.contains(i)
                          ? null
                          : () => setState(() => _picked.add(i))),
              ]),
              if (checked) ...[
                const SizedBox(height: 18),
                _feedback(context, s),
              ],
            ],
          ),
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
              ? _bigBtn(
                  'Davom',
                  () => _next(requeue: _ok != true),
                  color: _ok == true ? AppColors.success : AppColors.danger,
                )
              : _bigBtn('Tekshirish', _picked.isEmpty ? null : _check),
        ),
      ],
    );
  }

  Widget _feedback(BuildContext context, LabSentence s) {
    final ok = _ok == true;
    final color = ok ? AppColors.success : AppColors.danger;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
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
              style: TextStyle(fontWeight: FontWeight.w900, color: color)),
          const SizedBox(height: 8),
          ColorSentence(s),
          const SizedBox(height: 6),
          TextButton.icon(
            onPressed: () => Tts.instance.speak(s.speak),
            icon: const Icon(Icons.volume_up_rounded),
            label: const Text('Eshitish'),
          ),
        ],
      ),
    );
  }

  Widget _trapEx(BuildContext context, _Ex e) {
    final t = e.trap!;
    final options = e.flip ? [t.right, t.wrong] : [t.wrong, t.right];
    final checked = _ok != null;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('🕵️ Xatoni top: qaysi gap TO\'G\'RI?',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),
              for (var i = 0; i < 2; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    onTap: checked
                        ? null
                        : () {
                            final ok = options[i] == t.right;
                            setState(() {
                              _trapChoice = i;
                              _ok = ok;
                              if (!ok) _mistakes += 1;
                            });
                            Tts.instance.speak(t.right);
                          },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(
                          width: 2,
                          color: !checked
                              ? AppColors.muted(context)
                              : options[i] == t.right
                                  ? AppColors.success
                                  : (_trapChoice == i
                                      ? AppColors.danger
                                      : AppColors.muted(context)),
                        ),
                      ),
                      child: Text(options[i],
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ),
              if (checked)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: (_ok == true ? AppColors.success : AppColors.danger)
                        .withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: Text(
                      '${_ok == true ? "To'g'ri! 🎉" : "Xato."} ${t.why}',
                      style: const TextStyle(fontSize: 15, height: 1.4)),
                ),
            ],
          ),
        ),
        if (!checked)
          HelpSkipBar(
            onHelp: () => setState(() {
              _trapChoice = options.indexOf(t.right);
              _ok = false;
              _mistakes += 1;
            }),
            onSkip: () => _next(requeue: true),
            skipHint: 'savol oxirga suriladi',
          ),
        if (checked)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            child: _bigBtn('Davom', () => _next(requeue: _ok != true),
                color: _ok == true ? AppColors.success : AppColors.danger),
          ),
      ],
    );
  }

  Widget _result(BuildContext context) {
    final l = widget.lesson;
    final i = kLabLessons.indexWhere((x) => x.id == l.id);
    final nextLesson = i >= 0 && i + 1 < kLabLessons.length ? kLabLessons[i + 1] : null;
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
          _stars == 3 ? 'Ajoyib! Xatosiz!' : _stars == 2 ? 'Zo\'r!' : 'Yaxshi boshlanish!',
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
        child: Text('${l.emoji} Eslab qoling: ${l.rules.first}',
            style: const TextStyle(fontSize: 16, height: 1.4)),
      ),
      const SizedBox(height: 8),
      Text(
          _stars < 3
              ? "3 yulduz uchun darsni xatosiz qaytaring - takror eng yaxshi yodlash."
              : 'Ertaga yana bir marta takrorlang - xotira mustahkamlanadi.',
          style: TextStyle(fontSize: 12.5, color: AppColors.muted(context))),
    ], Column(mainAxisSize: MainAxisSize.min, children: [
      if (nextLesson != null)
        _bigBtn('Keyingi: ${nextLesson.title}', () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (_) => LabLessonScreen(lesson: nextLesson)),
          );
        }, color: AppColors.success),
      const SizedBox(height: 8),
      _bigBtn('Ro\'yxatga qaytish', () => Navigator.pop(context)),
    ]));
  }
}

class _Tile extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  final bool dim;
  const _Tile(this.text, {this.onTap, this.dim = false});

  @override
  Widget build(BuildContext context) => Opacity(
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
              child: Text(text,
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w700)),
            ),
          ),
        ),
      );
}
