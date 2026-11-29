import 'package:flutter/material.dart';

import '../main.dart';
import '../memory/memory_widgets.dart';
import '../theme.dart';
import 'coach.dart';

/// BOSh EKRAN: "Aqlli murabbiy" - ilova sizni kuzatib, o'zi moslashadi.
class CoachCard extends StatelessWidget {
  const CoachCard({super.key});

  @override
  Widget build(BuildContext context) {
    final coach = CoachStore.instance;
    return ListenableBuilder(
      listenable: Listenable.merge([coach, mastery]),
      builder: (context, _) {
        final n = coach.answersThisWeek();
        if (n < 8) {
          return _shell(context, [
            const Text(
              "Murabbiy sizni kuzatyapti. Yana bir necha mashq qiling - "
              "keyin zaif joyingiz va o'sishingiz shu yerda chiqadi.",
              style: TextStyle(fontSize: 13, height: 1.4),
            ),
          ]);
        }
        final acc = coach.accuracyThisWeek()!;
        final g = coach.growthPoints();
        final weak = coach.weakestFormat();
        final fading = mastery.fadingCount();
        final lines = <Widget>[
          Text(
            "Bu hafta: ${(acc * 100).round()}% to'g'ri ($n ta javob)"
            "${g == null ? '' : g >= 0 ? '  ▲ +$g%' : '  ▼ $g%'}",
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
          ),
          const SizedBox(height: 4),
          Text(
            g == null
                ? "O'tgan hafta bilan solishtirish keyingi hafta chiqadi."
                : g >= 0
                    ? "O'tgan haftadan yaxshiroq. Davom eting!"
                    : "O'tgan haftadan biroz past. Qiyin so'zlarni takrorlang.",
            style: TextStyle(fontSize: 12.5, color: AppColors.muted(context)),
          ),
          const SizedBox(height: 8),
          Text(
            'Qiyinlik (o\'zi moslanadi): '
            '${CoachStore.difficultyNames[coach.difficulty]}',
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
          ),
          if (weak != null) ...[
            const SizedBox(height: 4),
            Text(
              "Eng qiyini: ${CoachStore.formatName(weak.$1)} "
              "(${(weak.$2 * 100).round()}%) - imtihon va mashqlarda shundan "
              "ko'proq beriladi.",
              style: TextStyle(fontSize: 12.5, color: AppColors.muted(context)),
            ),
          ],
          if (fading > 0) ...[
            const SizedBox(height: 10),
            FilledButton(
              onPressed: () => MemoryRescueCard.startRescue(context),
              child: Text("Bugun: $fading ta so'zni takrorlang"),
            ),
          ],
        ];
        return _shell(context, lines);
      },
    );
  }

  Widget _shell(BuildContext context, List<Widget> kids) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.brandPurple.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('🧠 Aqlli murabbiy',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
            const SizedBox(height: 6),
            ...kids,
          ],
        ),
      );
}
