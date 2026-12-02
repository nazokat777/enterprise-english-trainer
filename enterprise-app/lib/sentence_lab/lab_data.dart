import 'package:flutter/material.dart';

/// GAP USTAXONASI - mazmun.
///
/// Gap bo'laklari rangli "g'ishtcha"lar: har so'z o'z roli bilan
/// belgilanadi (`word/ROL`). Rang xotirada "joy" yaratadi - o'quvchi
/// qoidani yod olmaydi, gapni RANGLAR TARTIBI sifatida ko'radi.
enum Role { s, v, o, x, a, n }

extension RoleInfo on Role {
  String get label => switch (this) {
        Role.s => 'KIM',
        Role.v => 'NIMA QILADI',
        Role.o => 'NIMANI / KIM',
        Role.x => 'QAYERDA / QACHON',
        Role.a => 'YORDAMCHI',
        Role.n => 'INKOR',
      };

  Color get color => switch (this) {
        Role.s => const Color(0xFF2563EB),
        Role.v => const Color(0xFFDC2626),
        Role.o => const Color(0xFF16A34A),
        Role.x => const Color(0xFFEA580C),
        Role.a => const Color(0xFF7C3AED),
        Role.n => const Color(0xFF64748B),
      };
}

class Tok {
  final String word;
  final Role role;
  const Tok(this.word, this.role);
}

class LabSentence {
  final List<Tok> toks;
  final String uz;
  const LabSentence(this.toks, this.uz);

  String get en => toks.map((t) => t.word).join(' ');

  /// Ovoz uchun: so'roq belgisi oldidagi bo'shliqsiz.
  String get speak => en.replaceAll(' ?', '?');
}

/// "xato" gap va to'g'risi.
class LabTrap {
  final String wrong;
  final String right;
  final String why;
  const LabTrap(this.wrong, this.right, this.why);
}

class LabLesson {
  final String id;
  final String emoji;
  final String title;

  /// Bir qatorli va'da: nima o'rganiladi.
  final String promise;

  /// Xotira hikoyasi (mnemonika) - kulgili, tasviriy.
  final String story;

  /// Qoida - 1-3 ta juda qisqa jumla.
  final List<String> rules;

  final List<LabSentence> sentences;
  final List<LabTrap> traps;
  const LabLesson({
    required this.id,
    required this.emoji,
    required this.title,
    required this.promise,
    required this.story,
    required this.rules,
    required this.sentences,
    required this.traps,
  });
}

/// "I/S like/V tea/O" -> [Tok]. Rol harflari: S V O X A N.
List<Tok> _t(String s) => [
      for (final p in s.split(' '))
        if (!p.contains('/'))
          Tok(p, Role.n) // "?" kabi belgi
        else
          Tok(
            p.substring(0, p.lastIndexOf('/')),
            switch (p.substring(p.lastIndexOf('/') + 1)) {
              'S' => Role.s,
              'V' => Role.v,
              'O' => Role.o,
              'X' => Role.x,
              'A' => Role.a,
              _ => Role.n,
            },
          ),
    ];

LabSentence _s(String tagged, String uz) => LabSentence(_t(tagged), uz);

final List<LabLesson> kLabLessons = [
  LabLesson(
    id: 'order',
    emoji: '🚂',
    title: 'Gap - poyezd',
    promise: 'Inglizcha gap doim bir xil tartibda quriladi',
    story: "Gapni POYEZD deb tasavvur qiling. 🚂 Oldida LOKOMOTIV - KIM. "
        "Keyin VAGON - NIMA QILADI. Keyin YUK - NIMANI. Eng oxirida DUM - "
        "QAYERDA va QACHON. Poyezd hech qachon orqaga yurmaydi, vagonlar "
        "joyini almashtirmaydi!",
    rules: [
      'KIM > NIMA QILADI > NIMANI > QAYERDA/QACHON',
      "O'zbekchada fe'l oxirda, inglizchada fe'l 2-o'rinda.",
    ],
    sentences: [
      _s('I/S like/V tea/O', 'Men choyni yoqtiraman'),
      _s('She/S reads/V books/O', "U (qiz) kitob o'qiydi"),
      _s('We/S eat/V bread/O', 'Biz non yeymiz'),
      _s('They/S play/V football/O in/X the/X park/X',
          "Ular bog'da futbol o'ynaydi"),
      _s('I/S drink/V water/O every/X day/X', 'Men har kuni suv ichaman'),
      _s('He/S opens/V the/O door/O', 'U (yigit) eshikni ochadi'),
    ],
    traps: [
      LabTrap('Like I tea', 'I like tea', 'Lokomotiv (KIM) har doim birinchi.'),
      LabTrap('I tea like', 'I like tea', "Fe'l 2-o'rinda, oxirda emas!"),
    ],
  ),
  LabLesson(
    id: 'be',
    emoji: '🏠',
    title: 'am / is / are',
    promise: '"Bo\'lmoq" fe\'li: kim bilan qaysi biri',
    story: "Uch xonali uy. 🏠 AM - yolg'iz yashaydi, faqat I (men) bilan. "
        "IS - yakka-yagonalar xonasi: he, she, it. ARE - olomon xonasi: "
        "you, we, they. Yodlash: «AM yolg'iz, IS yakka, ARE olomon».",
    rules: [
      'I > am',
      'he / she / it > is',
      'you / we / they > are',
    ],
    sentences: [
      _s('I/S am/A a/O student/O', 'Men talabaman'),
      _s('She/S is/A a/O teacher/O', "U (qiz) o'qituvchi"),
      _s('He/S is/A at/X home/X', 'U (yigit) uyda'),
      _s('We/S are/A happy/O', 'Biz xursandmiz'),
      _s('They/S are/A in/X the/X park/X', "Ular bog'da"),
      _s('You/S are/A my/O friend/O', "Sen mening do'stimsan"),
    ],
    traps: [
      LabTrap('She are a teacher', 'She is a teacher',
          'she - yakka-yagona, demak IS.'),
      LabTrap('I is happy', 'I am happy', 'I faqat AM bilan yashaydi.'),
    ],
  ),
  LabLesson(
    id: 'present',
    emoji: '🐍',
    title: 'He / She / It + S',
    promise: "Hozirgi zamon: fe'lga qachon S qo'shiladi",
    story: "HE, SHE, IT - uchta och ilon 🐍. Ular fe'ldan keyin S harfini "
        "«yeb» qo'yadi: like > likeS. Qolgan hamma (I, you, we, they) "
        "ilonsiz - fe'l o'zgarmaydi. «Uchta ilon - uchta S».",
    rules: [
      "he / she / it + fe'l + S  (likes, works)",
      "I / you / we / they + fe'l (like, work)",
    ],
    sentences: [
      _s('I/S like/V coffee/O', 'Men kofe yoqtiraman'),
      _s('He/S likes/V tea/O', 'U (yigit) choyni yoqtiradi'),
      _s('She/S works/V in/X a/X bank/X', 'U (qiz) bankda ishlaydi'),
      _s('We/S play/V football/O', "Biz futbol o'ynaymiz"),
      _s('It/S rains/V every/X day/X', "Har kuni yomg'ir yog'adi"),
      _s('My/S sister/S drinks/V milk/O', 'Singlim sut ichadi'),
    ],
    traps: [
      LabTrap('He like tea', 'He likes tea', 'HE ilon - S ni yeydi: likeS.'),
      LabTrap('They plays football', 'They play football',
          "They ilon emas - S yo'q."),
    ],
  ),
  LabLesson(
    id: 'neg',
    emoji: '🚫',
    title: "Inkor: don't / doesn't",
    promise: 'Gapni "yo\'q" qilish',
    story: "DOESN'T - qo'riqchi 🛡️. U S harfini o'zi olib ketadi, shuning "
        "uchun undan keyingi fe'l «toza» qoladi: doesn't like (likeS emas!). "
        "DON'T - oddiy qo'riqchi, I/you/we/they bilan.",
    rules: [
      "I/you/we/they + don't + fe'l",
      "he/she/it + doesn't + fe'l (S yo'q!)",
    ],
    sentences: [
      _s("I/S don't/N like/V tea/O", 'Men choyni yoqtirmayman'),
      _s("She/S doesn't/N eat/V meat/O", "U (qiz) go'sht yemaydi"),
      _s("We/S don't/N work/V on/X Sunday/X",
          'Biz yakshanba kuni ishlamaymiz'),
      _s("He/S doesn't/N play/V football/O", "U (yigit) futbol o'ynamaydi"),
      _s("They/S don't/N speak/V French/O", 'Ular fransuzcha gapirmaydi'),
      _s("It/S doesn't/N rain/V here/X", "Bu yerda yomg'ir yog'maydi"),
    ],
    traps: [
      LabTrap("She doesn't likes tea", "She doesn't like tea",
          "Qo'riqchi S ni olib ketdi - fe'lda S qolmaydi."),
      LabTrap("He don't work", "He doesn't work", "he - ilon, demak DOESN'T."),
    ],
  ),
  LabLesson(
    id: 'ask',
    emoji: '❓',
    title: 'Savol: Do / Does',
    promise: 'Savol gap qurish',
    story: "Savolda yordamchi DO/DOES «oldinga yuguradi» 🏃 va gap "
        "boshiga o'tadi. Qolgani xuddi inkordagidek: Does she WORK (S yo'q). "
        "Oxirida so'roq belgisi - savolning dumi ❓.",
    rules: [
      "Do + I/you/we/they + fe'l ?",
      "Does + he/she/it + fe'l ?  (S yo'q!)",
    ],
    sentences: [
      _s('Do/A you/S like/V tea/O ?', 'Siz choyni yoqtirasizmi?'),
      _s('Does/A she/S work/V here/X ?', "U (qiz) shu yerda ishlaydimi?"),
      _s('Do/A they/S speak/V English/O ?', 'Ular inglizcha gapiradimi?'),
      _s('Does/A he/S play/V football/O ?', "U (yigit) futbol o'ynaydimi?"),
      _s('Where/X do/A you/S live/V ?', 'Siz qayerda yashaysiz?'),
      _s('What/O does/A she/S eat/V ?', 'U (qiz) nima yeydi?'),
    ],
    traps: [
      LabTrap('Does she works here', 'Does she work here',
          "Does S ni olib ketdi - fe'l toza."),
      LabTrap('You do like tea', 'Do you like tea',
          'Savolda DO oldinga yuguradi.'),
    ],
  ),
  LabLesson(
    id: 'can',
    emoji: '💪',
    title: "can / can't",
    promise: '"Qila olaman" - eng oson gap',
    story: "CAN - kuchli pahlavon 💪. U hech kimga bo'ysunmaydi: "
        "o'ziga S ham, TO ham qo'shtirmaydi. Faqat CAN + fe'l. "
        "He cans? Yo'q! He CAN.",
    rules: ["can + fe'l (hamma uchun bir xil)", "can't = qila olmayman"],
    sentences: [
      _s('I/S can/A swim/V', 'Men suza olaman'),
      _s('She/S can/A speak/V English/O', 'U (qiz) inglizcha gapira oladi'),
      _s("He/S can't/N drive/V a/O car/O", 'U (yigit) mashina hayday olmaydi'),
      _s("We/S can't/N come/V today/X", 'Biz bugun kela olmaymiz'),
      _s('Can/A you/S help/V me/O ?', 'Menga yordam bera olasizmi?'),
      _s('They/S can/A run/V fast/X', 'Ular tez yugura oladi'),
    ],
    traps: [
      LabTrap('He cans swim', 'He can swim',
          'Pahlavon CAN hech qachon S olmaydi.'),
      LabTrap('She can to sing', 'She can sing',
          'CAN dan keyin TO kerak emas.'),
    ],
  ),
  LabLesson(
    id: 'cont',
    emoji: '🎥',
    title: 'Hozir: am/is/are + ING',
    promise: '"Hozir qilyapman" zamoni',
    story: "ING - kamera 🎥. Hozir, shu daqiqada nima bo'layotganini "
        "yozib olyapti. Kamera uchun uch narsa kerak: AM/IS/ARE (uydagi "
        "uch xona esingizdami?) + fe'l + ING.",
    rules: ["am/is/are + fe'l-ING", 'inkor: am/is/are + not + fe\'l-ING'],
    sentences: [
      _s('I/S am/A reading/V a/O book/O', "Men kitob o'qiyapman"),
      _s('She/S is/A cooking/V dinner/O',
          'U (qiz) kechki ovqat tayyorlayapti'),
      _s('They/S are/A playing/V in/X the/X park/X', "Ular bog'da o'ynayapti"),
      _s('He/S is/A not/N sleeping/V', 'U (yigit) uxlamayapti'),
      _s('We/S are/A watching/V TV/O now/X',
          "Biz hozir televizor ko'ryapmiz"),
      _s('Are/A you/S eating/V ?', 'Siz ovqatlanyapsizmi?'),
    ],
    traps: [
      LabTrap('I reading now', 'I am reading now',
          'Kamera (ING) yolg\'iz ishlamaydi - AM/IS/ARE kerak.'),
      LabTrap('She is cook', 'She is cooking', "IS bor, lekin kamera (ING) yo'q."),
    ],
  ),
  LabLesson(
    id: 'past',
    emoji: '⏪',
    title: "O'tgan zamon: -ed",
    promise: 'Kecha nima qilgan edingiz',
    story: "ED - «kecha» poyezdining oxirgi vagoni ⏪. Kecha bo'lgan "
        "hamma narsa -ED bilan tugaydi (watched, cooked). Inkor va "
        "savolda DID olib ketadi - fe'l yana «toza»: didn't WORK.",
    rules: [
      "fe'l + ED  (watched, played)",
      "didn't + fe'l  (ED yo'q!)",
      "Did + kim + fe'l ?",
    ],
    sentences: [
      _s('I/S watched/V TV/O yesterday/X', "Men kecha televizor ko'rdim"),
      _s('She/S cooked/V dinner/O', 'U (qiz) kechki ovqat pishirdi'),
      _s('We/S played/V football/O', "Biz futbol o'ynadik"),
      _s('They/S visited/V us/O last/X week/X',
          "Ular o'tgan hafta bizning uyga keldi"),
      _s("He/S didn't/N work/V yesterday/X", 'U (yigit) kecha ishlamadi'),
      _s('Did/A you/S call/V her/O ?', "Siz unga qo'ng'iroq qildingizmi?"),
    ],
    traps: [
      LabTrap("She didn't worked", "She didn't work",
          "DID ED ni olib ketdi - fe'l toza."),
      LabTrap('I watch TV yesterday', 'I watched TV yesterday',
          'Kecha - demak ED vagoni kerak.'),
    ],
  ),
  LabLesson(
    id: 'future',
    emoji: '🔮',
    title: 'Kelasi: will / going to',
    promise: 'Kelajak haqida gapirish',
    story: "WILL - sehrgarning tayoqchasi 🔮: tegsa, fe'l kelajakka "
        "o'tadi. U pahlavon CAN ning ukasi: S ham, TO ham yo'q. "
        "GOING TO esa «rejam bor» - uch so'z, bitta bo'lak.",
    rules: ["will + fe'l  (hamma uchun bir xil)", "am/is/are + going to + fe'l"],
    sentences: [
      _s('I/S will/A call/V you/O', "Men senga qo'ng'iroq qilaman"),
      _s('She/S will/A come/V tomorrow/X', 'U (qiz) ertaga keladi'),
      _s('We/S are/A going/A to/A eat/V', 'Biz ovqatlanmoqchimiz'),
      _s("They/S won't/N be/V late/X", 'Ular kech qolmaydi'),
      _s('It/S will/A rain/V tonight/X', "Bugun kechqurun yomg'ir yog'adi"),
      _s('He/S is/A going/A to/A study/V', "U (yigit) o'qimoqchi"),
    ],
    traps: [
      LabTrap('She will comes', 'She will come', "Tayoqcha tegdi - S yo'q."),
      LabTrap('I will to go', 'I will go', 'WILL dan keyin TO kerak emas.'),
    ],
  ),
  LabLesson(
    id: 'there',
    emoji: '📍',
    title: 'There is / There are',
    promise: '"Bor" - narsa bor, odam bor',
    story: "THERE - xaritadagi qizil nuqta 📍: «shu yerda bor!». "
        "Keyin sanaymiz: bitta narsa - IS, ko'p narsa - ARE. "
        "Yodlash: «Bitta - IS, ko'p - ARE, nuqta - THERE».",
    rules: [
      'There is + bitta narsa',
      "There are + ko'p narsa",
      'Savol: Is there...? Are there...?',
    ],
    sentences: [
      _s('There/S is/A a/O cat/O in/X the/X garden/X', "Bog'da mushuk bor"),
      _s('There/S are/A two/O books/O on/X the/X table/X',
          'Stolda ikkita kitob bor'),
      _s("There/S isn't/N any/O milk/O", "Sut yo'q"),
      _s('Is/A there/S a/O bank/O near/X here/X ?', 'Bu yaqinda bank bormi?'),
      _s('There/S are/A many/O people/O here/X', "Bu yerda ko'p odam bor"),
      _s('Are/A there/S any/O eggs/O ?', 'Tuxum bormi?'),
    ],
    traps: [
      LabTrap('There is two cats', 'There are two cats',
          "Ikkita - ko'p, demak ARE."),
      LabTrap('There are a book', 'There is a book', 'Bitta kitob - IS.'),
    ],
  ),
  LabLesson(
    id: 'have',
    emoji: '🎒',
    title: 'have / has',
    promise: '"Bor, egalik qiladi" fe\'li',
    story: "HAVE - sumka 🎒. Ilonlar (he, she, it) sumkani «HAS» deb "
        "oladi - S yana ularda! Qolganlar oddiy HAVE. Inkor va savolda "
        "qo'riqchi yana S ni olib ketadi: doesn't HAVE.",
    rules: [
      'I/you/we/they have',
      'he/she/it has',
      "doesn't have / Do you have?",
    ],
    sentences: [
      _s('I/S have/V a/O dog/O', 'Mening itim bor'),
      _s('She/S has/V a/O car/O', 'Uning (qiz) mashinasi bor'),
      _s('We/S have/V two/O sons/O', "Bizning ikki o'g'limiz bor"),
      _s("He/S doesn't/N have/V a/O phone/O", "Uning (yigit) telefoni yo'q"),
      _s('Do/A you/S have/V a/O pen/O ?', 'Sizda ruchka bormi?'),
      _s('It/S has/V four/O legs/O', "Uning to'rtta oyog'i bor"),
    ],
    traps: [
      LabTrap('He have a car', 'He has a car', 'He - ilon: HAS.'),
      LabTrap("She doesn't has a car", "She doesn't have a car",
          "Qo'riqchi S ni olib ketdi: HAVE."),
    ],
  ),
];
