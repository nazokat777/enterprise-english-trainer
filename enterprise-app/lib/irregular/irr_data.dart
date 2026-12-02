/// NOTO'G'RI FE'LLAR - mazmun.
///
/// 100 ta fe'lni tartibsiz yodlash o'rniga ular O'XShASh OILALARGA
/// bo'linadi (masalan, hammasi -ought bilan tugaydi). Har oilaga bitta
/// kulgili tasviriy hikoya - xotira alohida so'zni emas, rasmni
/// eslaydi. Oila ichidagi naqsh (pattern) qolgan fe'llarni ham
/// "tahmin qilish" imkonini beradi.
class IrrVerb {
  final String v1, v2, v3, uz;

  /// Gap uchun: "Yesterday {sub} ___ {obj}."
  final String sub, obj;

  /// Alohida eslatma (masalan, o'qilishi).
  final String note;
  const IrrVerb(this.v1, this.v2, this.v3, this.uz, this.obj,
      {this.sub = 'I', this.note = ''});

  String get have => sub == 'It' || sub == 'He' || sub == 'She' ? 'has' : 'have';
  String get pastSentence => 'Yesterday $sub ___ $obj.';
  String get perfectSentence => '$sub $have ___ $obj.';
}

class IrrFamily {
  final String id, emoji, title, pattern, story;
  final List<IrrVerb> verbs;
  const IrrFamily({
    required this.id,
    required this.emoji,
    required this.title,
    required this.pattern,
    required this.story,
    required this.verbs,
  });
}

const List<IrrFamily> kIrrFamilies = [
  IrrFamily(
    id: 'frozen',
    emoji: '❄️',
    title: 'Muzlatgich',
    pattern: 'Uchala shakl BIR XIL: cut - cut - cut',
    story: "Bu fe'llar muzlatgichga tushib qolgan ❄️ - hech qachon "
        "o'zgarmaydi! Bugun kesaman, kecha kesdim, kesib bo'ldim - "
        "baribir CUT. Eng oson guruh: faqat bittasini yodlaysiz.",
    verbs: [
      IrrVerb('cut', 'cut', 'cut', 'kesmoq', 'the bread'),
      IrrVerb('put', 'put', 'put', "qo'ymoq", 'the book on the table'),
      IrrVerb('hit', 'hit', 'hit', 'urmoq', 'the ball'),
      IrrVerb('shut', 'shut', 'shut', 'yopmoq', 'the door'),
      IrrVerb('hurt', 'hurt', 'hurt', "og'ritmoq", 'my hand'),
      IrrVerb('cost', 'cost', 'cost', 'narxi bo\'lmoq', 'ten dollars', sub: 'It'),
      IrrVerb('read', 'read', 'read', "o'qimoq", 'a book',
          note: "yoziladi bir xil, o'qilishi: red (v2, v3)"),
    ],
  ),
  IrrFamily(
    id: 'ought',
    emoji: '🏭',
    title: 'OUGHT fabrikasi',
    pattern: 'buy - BOUGHT - BOUGHT (V2 = V3, -ought / -aught)',
    story: "Katta fabrika 🏭: kirishda oddiy fe'llar, chiqishda hammasi "
        "«OUGHT» yoki «AUGHT» tamg'ali. Men BOUGHT, BROUGHT, THOUGHT, "
        "CAUGHT, TAUGHT, FOUGHT - butun ko'cha OUGHT! Ikkinchi va "
        "uchinchi shakl bir xil - bittasini yodlaysiz.",
    verbs: [
      IrrVerb('buy', 'bought', 'bought', 'sotib olmoq', 'a car'),
      IrrVerb('bring', 'brought', 'brought', 'olib kelmoq', 'a gift'),
      IrrVerb('think', 'thought', 'thought', "o'ylamoq", 'about it'),
      IrrVerb('catch', 'caught', 'caught', 'tutmoq', 'the ball'),
      IrrVerb('teach', 'taught', 'taught', "o'rgatmoq", 'English'),
      IrrVerb('fight', 'fought', 'fought', 'kurashmoq', 'for him'),
    ],
  ),
  IrrFamily(
    id: 'tend',
    emoji: '🔚',
    title: 'T bilan tugaydi',
    pattern: 'keep - KEPT - KEPT (V2 = V3, oxiri T)',
    story: "Oxirgi harf T bo'lib «yopiladi» 🔚, xuddi nuqta kabi. "
        "Keep > KEPT, sleep > SLEPT, feel > FELT, send > SENT. "
        "Eslash: «Kept, slept, felt, left, sent, spent - T nuqta!». "
        "Ikkinchi va uchinchi shakl yana bir xil.",
    verbs: [
      IrrVerb('keep', 'kept', 'kept', 'saqlamoq', 'the money'),
      IrrVerb('sleep', 'slept', 'slept', 'uxlamoq', 'well'),
      IrrVerb('feel', 'felt', 'felt', 'his qilmoq', 'tired'),
      IrrVerb('leave', 'left', 'left', 'tark etmoq', 'home'),
      IrrVerb('send', 'sent', 'sent', 'yubormoq', 'a message'),
      IrrVerb('spend', 'spent', 'spent', 'sarflamoq', 'money'),
      IrrVerb('build', 'built', 'built', 'qurmoq', 'a house'),
    ],
  ),
  IrrFamily(
    id: 'iau',
    emoji: '🔔',
    title: 'I - A - U qo\'ng\'irog\'i',
    pattern: 'sing - SANG - SUNG (i, a, u)',
    story: "Qo'ng'iroq 🔔: DING - DANG - DUNG! Unli tovush har safar "
        "o'zgaradi: I, keyin A, keyin U. Sing - sang - sung, drink - "
        "drank - drunk, swim - swam - swum. Faqat run - ran - RUN "
        "(oxirgisi bugungi bilan bir xil).",
    verbs: [
      IrrVerb('sing', 'sang', 'sung', "qo'shiq aytmoq", 'a song'),
      IrrVerb('drink', 'drank', 'drunk', 'ichmoq', 'water'),
      IrrVerb('swim', 'swam', 'swum', 'suzmoq', 'in the river'),
      IrrVerb('begin', 'began', 'begun', 'boshlamoq', 'to work'),
      IrrVerb('ring', 'rang', 'rung', "jiringlamoq", 'the bell'),
      IrrVerb('run', 'ran', 'run', 'yugurmoq', 'fast'),
    ],
  ),
  IrrFamily(
    id: 'ewn',
    emoji: '🌬️',
    title: 'EW va N shamoli',
    pattern: 'know - KNEW - KNOWN (ew, keyin N)',
    story: "Shamol esdi 🌬️: «ewww!» - ikkinchi shakl EW bilan tugaydi "
        "(knew, grew, threw, flew, drew, blew). Shamol ketgach, N "
        "qoladi - uchinchi shakl N bilan tugaydi: known, grown, thrown, "
        "flown, drawn, blown.",
    verbs: [
      IrrVerb('know', 'knew', 'known', 'bilmoq', 'him'),
      IrrVerb('grow', 'grew', 'grown', "o'stirmoq", 'flowers'),
      IrrVerb('throw', 'threw', 'thrown', 'otmoq', 'the ball'),
      IrrVerb('fly', 'flew', 'flown', 'uchmoq', 'to Paris'),
      IrrVerb('draw', 'drew', 'drawn', 'chizmoq', 'a picture'),
      IrrVerb('blow', 'blew', 'blown', 'puflamoq', 'the candle'),
    ],
  ),
  IrrFamily(
    id: 'oen',
    emoji: '🎁',
    title: 'O va EN sovg\'asi',
    pattern: 'take - TOOK - TAKEN (o, keyin + EN)',
    story: "Sovg'a qutisi 🎁: ikkinchi shaklda O harfi paydo bo'ladi "
        "(took, broke, spoke, chose, stole, woke). Uchinchi shaklda "
        "o'sha so'zga EN «lenta» bog'lanadi: taken, broken, spoken, "
        "chosen, stolen, woken. «Avval O, keyin EN».",
    verbs: [
      IrrVerb('take', 'took', 'taken', 'olmoq', 'a photo'),
      IrrVerb('break', 'broke', 'broken', 'sindirmoq', 'the window'),
      IrrVerb('speak', 'spoke', 'spoken', 'gapirmoq', 'English'),
      IrrVerb('choose', 'chose', 'chosen', 'tanlamoq', 'a book'),
      IrrVerb('steal', 'stole', 'stolen', "o'g'irlamoq", 'a bag'),
      IrrVerb('wake', 'woke', 'woken', 'uyg\'otmoq', 'the baby'),
    ],
  ),
  IrrFamily(
    id: 'en2',
    emoji: '🧦',
    title: 'Katta EN guruhi',
    pattern: 'write - wrote - WRITTEN (uchinchisi EN bilan tugaydi)',
    story: "Paypoq juftligi 🧦: bu fe'llarning uchinchi shakli doim EN "
        "bilan tugaydi. Qo'sh harfga e'tibor: wriTTen, riDDen, "
        "forgoTTen - ular «qo'sh paypoq» kiyadi. Eat - ATE - eaTEN, "
        "give - GAVE - giVEN.",
    verbs: [
      IrrVerb('write', 'wrote', 'written', 'yozmoq', 'a letter'),
      IrrVerb('drive', 'drove', 'driven', 'haydamoq', 'a car'),
      IrrVerb('ride', 'rode', 'ridden', 'minmoq', 'a horse'),
      IrrVerb('eat', 'ate', 'eaten', 'yemoq', 'an apple'),
      IrrVerb('give', 'gave', 'given', 'bermoq', 'a gift'),
      IrrVerb('forget', 'forgot', 'forgotten', 'unutmoq', 'his name'),
    ],
  ),
  IrrFamily(
    id: 'top1',
    emoji: '⭐',
    title: 'Eng muhim 6 ta',
    pattern: 'go - WENT - GONE (har biri o\'zgacha)',
    story: "Bular mashhur yulduzlar ⭐ - ularni har kuni ishlatasiz, "
        "shuning uchun alohida yodlanadi. GO: «Vent» (shamol) uni olib "
        "ketdi: WENT. Ketib bo'ldi: GONE. BE: «Uas»i (WAS) men bilan, "
        "«uer»i (WERE) biz bilan - ikkita yulduz.",
    verbs: [
      IrrVerb('be', 'was', 'been', "bo'lmoq", 'at home',
          note: "I/he/she/it - was; you/we/they - were"),
      IrrVerb('have', 'had', 'had', 'ega bo\'lmoq', 'a dog'),
      IrrVerb('do', 'did', 'done', 'qilmoq', 'my homework'),
      IrrVerb('go', 'went', 'gone', 'bormoq', 'to school'),
      IrrVerb('see', 'saw', 'seen', "ko'rmoq", 'a film'),
      IrrVerb('come', 'came', 'come', 'kelmoq', 'home'),
    ],
  ),
  IrrFamily(
    id: 'top2',
    emoji: '🌟',
    title: 'Yana 8 ta mashhur',
    pattern: 'get - GOT - GOT, say - SAID - SAID',
    story: "Ikkinchi yulduzlar guruhi 🌟. Yarmi V2 = V3: got, made, "
        "said, told, found, won, sat, stood. Hikoya: «Men TOPDIM "
        "(found), YUTDIM (won), OLDIM (got), AYTDIM (said), "
        "TURDIM (stood) - hammasi bir xil ikki marta!»",
    verbs: [
      IrrVerb('get', 'got', 'got', 'olmoq', 'a letter'),
      IrrVerb('make', 'made', 'made', 'yasamoq', 'a cake'),
      IrrVerb('say', 'said', 'said', 'aytmoq', 'hello'),
      IrrVerb('tell', 'told', 'told', 'aytib bermoq', 'a story'),
      IrrVerb('find', 'found', 'found', 'topmoq', 'a key'),
      IrrVerb('win', 'won', 'won', 'yutmoq', 'the game'),
      IrrVerb('sit', 'sat', 'sat', "o'tirmoq", 'on the sofa'),
      IrrVerb('stand', 'stood', 'stood', 'turmoq', 'at the door'),
    ],
  ),
  IrrFamily(
    id: 'rest',
    emoji: '🧩',
    title: 'Qolganlar',
    pattern: 'hear - HEARD, meet - MET, pay - PAID',
    story: "Qolgan mashhurlar 🧩: ularning hammasida V2 = V3 (bitta "
        "yodlaysiz): heard, met, paid, lost, sold, meant. Rasm: «Men "
        "ESHITDIM (heard), UCHRATDIM (met), TO'LADIM (paid), "
        "YO'QOTDIM (lost), SOTDIM (sold)» - qisqa ko'cha hikoyasi.",
    verbs: [
      IrrVerb('hear', 'heard', 'heard', 'eshitmoq', 'a noise'),
      IrrVerb('meet', 'met', 'met', 'uchratmoq', 'my friend'),
      IrrVerb('pay', 'paid', 'paid', "to'lamoq", 'the bill'),
      IrrVerb('lose', 'lost', 'lost', "yo'qotmoq", 'my keys'),
      IrrVerb('sell', 'sold', 'sold', 'sotmoq', 'a car'),
      IrrVerb('mean', 'meant', 'meant', "ma'no bermoq", 'it'),
    ],
  ),
];
