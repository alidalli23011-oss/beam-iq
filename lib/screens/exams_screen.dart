import 'package:flutter/material.dart';
import '../beam_language.dart';
import '../lab_theme.dart';

String _isolateEngineeringRuns(String value) => value.replaceAllMapped(
  RegExp(
    r'[A-Za-z0-9\u0370-\u03FF\u2070-\u209F]+(?:[_#×·./%−+=:()′-][A-Za-z0-9\u0370-\u03FF\u2070-\u209F\u2070-\u209F]+)*',
  ),
  (match) => '\u2066${match[0]}\u2069',
);

class ExamQuestion {
  final int stage;
  final String course, title, options, answer, solution;
  ExamQuestion(
    this.stage,
    this.course,
    this.title,
    this.options,
    this.answer,
    this.solution,
  );
}

class ExamsScreen extends StatefulWidget {
  const ExamsScreen({super.key});
  @override
  State<ExamsScreen> createState() => _ExamsScreenState();
}

class _ExamsScreenState extends State<ExamsScreen> {
  int stage = 0, index = 0;
  String? selected;
  int score = 0;
  bool graded = false;
  static final questions = <ExamQuestion>[
    ExamQuestion(
      1,
      'ميكانيك هندسي / Hibbeler',
      'عتبة بسيطة L=6m تحمل w=10kN/m وقوة P=30kN في المنتصف. احسب R_A؟',
      '30 kN|45 kN|60 kN|15 kN',
      '45 kN',
      'RA = (wL/2 × L/2)/(L) + P/2 = wL/2 + P/2 = 30 + 15 = 45 kN.',
    ),
    ExamQuestion(
      1,
      'خواص المقاطع',
      'مستطيل b=300mm وh=600mm. احسب Ix؟',
      '5.4×10⁹ mm⁴|1.62×10¹⁰ mm⁴|2.7×10⁹ mm⁴|10.8×10⁹ mm⁴',
      '5.4×10⁹ mm⁴',
      'Ix = bh³/12 = 300×600³/12 = 5.4×10⁹ mm⁴.',
    ),
    ExamQuestion(
      2,
      'مقاومة مواد / Beer & Johnston',
      'قضيب مساحة A=500mm² وقوة شد P=100kN. احسب σ؟',
      '100 MPa|200 MPa|50 MPa|250 MPa',
      '200 MPa',
      'σ=P/A=100000/500=200 MPa.',
    ),
    ExamQuestion(
      2,
      'مقاومة المواد',
      'عتبة h=400mm، I=4×10⁸mm⁴ وM=80kN·m. احسب σmax؟',
      '20 MPa|40 MPa|80 MPa|160 MPa',
      '40 MPa',
      'σmax=My/I=(80×10⁶×200)/(4×10⁸)=40 MPa.',
    ),
    ExamQuestion(
      2,
      'مساحة هندسية',
      'BM=35.50m، BS=1.45m، FS=2.15m. احسب المنسوب الجديد؟',
      '33.80 m|34.80 m|35.80 m|36.20 m',
      '34.80 m',
      'HI=35.50+1.45=36.95m؛ RL=36.95−2.15=34.80m.',
    ),
    ExamQuestion(
      3,
      'نظرية الإنشاءات / Hibbeler',
      'كابولي طول L=4m يحمل P=15kN في طرفه الحر. عزم المسند؟',
      '30 kN·m|45 kN·m|60 kN·m|75 kN·m',
      '60 kN·m',
      'M_fixed=P×L=15×4=60 kN·m.',
    ),
    ExamQuestion(
      3,
      'ميكانيك التربة / Das',
      'عينة رطبة 220g وجافة 180g. احسب w؟',
      '18.18%|22.22%|25%|20%',
      '22.22%',
      'w=(220−180)/180×100=22.22%.',
    ),
    ExamQuestion(
      3,
      'تصميم الخرسانة / ACI 318',
      'معادلة الأحمال التصميمية لـ D وL؟',
      'U=1.4D|U=1.2D+1.6L|U=1.2D+L|U=0.9D+1.6L',
      'U=1.2D+1.6L',
      'وفق ترابط ACI الأساسي: U=1.2D+1.6L.',
    ),
    ExamQuestion(
      3,
      'تكنولوجيا الخرسانة',
      'كثافة الخرسانة المسلحة التقريبية؟',
      '20 kN/m³|24 kN/m³|25 kN/m³|78 kN/m³',
      '24 kN/m³',
      'تستخدم الكثافة الوزنية 24 kN/m³ في الحسابات الإنشائية.',
    ),
    ExamQuestion(
      4,
      'هندسة الأساسات',
      'qu=450kPa وFS=3. احسب qall؟',
      '135 kPa|150 kPa|300 kPa|450 kPa',
      '150 kPa',
      'qall=qu/FS=450/3=150 kPa.',
    ),
  ];
  List<ExamQuestion> get list => stage == 0
      ? questions
      : questions.where((q) => q.stage == stage).toList();
  void next() {
    if (selected == null) return;
    if (!graded) {
      graded = true;
      if (selected == list[index].answer) score++;
    } else {
      setState(() {
        index = (index + 1) % list.length;
        selected = null;
        graded = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = list[index];
    final opts = q.options.split('|');
    return LabPage(
      eyebrow: 'تقييم جامعي',
      title: 'بنك الاختبارات الجامعية الحقيقية',
      description: context.beamText(
        'اختبارات هندسية مع حلول تفصيلية فورية.',
        'Engineering quizzes with concise worked solutions.',
      ),
      icon: Icons.quiz_rounded,
      child: LabCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final s in [0, 1, 2, 3, 4])
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 6),
                      child: ChoiceChip(
                        label: Text(s == 0 ? 'امتحان شامل' : 'المرحلة $s'),
                        selected: stage == s,
                        onSelected: (v) => setState(() {
                          stage = s;
                          index = 0;
                          selected = null;
                          graded = false;
                          score = 0;
                        }),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'السؤال ${index + 1} من ${list.length} · الدرجة $score',
              style: TextStyle(color: LabColors.teal),
            ),
            const SizedBox(height: 8),
            Text(
              _isolateEngineeringRuns(q.course),
              textDirection: TextDirection.rtl,
              style: TextStyle(
                color: LabColors.amber,
                fontSize: 11,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _isolateEngineeringRuns(q.title),
              textDirection: TextDirection.rtl,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 12),
            for (final o in opts)
              Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: InkWell(
                  onTap: graded ? null : (() => setState(() => selected = o)),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: selected == o
                          ? LabColors.teal.withValues(alpha: .12)
                          : LabColors.background,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: selected == o
                            ? LabColors.teal
                            : LabColors.border,
                      ),
                    ),
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(o, style: const TextStyle(height: 1.6)),
                    ),
                  ),
                ),
              ),
            if (graded) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: LabColors.surfaceRaised,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      selected == q.answer ? 'إجابة صحيحة ✓' : 'إجابة خاطئة ×',
                      style: TextStyle(
                        color: selected == q.answer
                            ? LabColors.teal
                            : LabColors.red,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      _isolateEngineeringRuns(q.solution),
                      textDirection: TextDirection.rtl,
                      style: const TextStyle(height: 1.6),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: selected == null ? null : next,
              child: Text(
                graded
                    ? (index == list.length - 1
                          ? 'إعادة الامتحان'
                          : 'السؤال التالي')
                    : 'اعتماد الإجابة',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
