import 'package:flutter/material.dart';
import '../beam_language.dart';
import '../lab_theme.dart';

class CurriculumScreen extends StatelessWidget {
  const CurriculumScreen({super.key});
  @override
  Widget build(BuildContext context) {
    const stages = [
      (
        'المرحلة الأولى',
        ['ميكانيك هندسي', 'الرسم الهندسي', 'الجبر والرياضيات', 'خواص المقاطع'],
        ['Hibbeler', 'Higdon'],
        ['R_A = ΣM_B/L', 'Ix = bh³/12', 'ΣF=0، ΣM=0'],
      ),
      (
        'المرحلة الثانية',
        ['مقاومة المواد', 'مساحة هندسية', 'إنشاء', 'جبر خطي'],
        ['Beer & Johnston', 'Friedman'],
        ['σ=P/A', 'τ=VQ/Ib', 'HI=BM+BS'],
      ),
      (
        'المرحلة الثالثة',
        [
          'نظرية الإنشاءات',
          'ميكانيك التربة',
          'تصميم خرسانة',
          'تكنولوجيا الخرسانة',
        ],
        ['Hibbeler', 'Das', 'ACI 318'],
        ['Mu=1.2MD+1.6ML', 'w=(Ww/Wd)×100', 'ρmin≤ρ≤ρmax'],
      ),
      (
        'المرحلة الرابعة',
        ['تصميم إنشائي متقدم', 'هندسة الأساسات', 'تحليل زمني', 'مشروع تخرج'],
        ['ACI 318', 'Das', 'Hibbeler'],
        ['qall=qu/FS', 'γc=24 kN/m³', 'γsteel=78 kN/m³'],
      ),
    ];
    return LabPage(
      eyebrow: 'دليل جامعي',
      title: 'خارطة مناهج الهندسة المدنية في العراق',
      description: context.beamText(
        'استعرض مقررات الهندسة حسب المراحل الدراسية.',
        'Browse civil engineering courses by academic stage.',
      ),
      icon: Icons.map_rounded,
      child: LayoutBuilder(
        builder: (c, x) => Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final s in stages)
              SizedBox(
                width: x.maxWidth < 850
                    ? double.infinity
                    : (x.maxWidth - 36) / 2,
                child: LabCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        s.$1,
                        style: TextStyle(
                          color: LabColors.teal,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'المواد الأساسية',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      ...s.$2.map(
                        (e) =>
                            Text('• $e', style: const TextStyle(fontSize: 11)),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'المصادر المعتمدة',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        s.$3.join('، '),
                        style: TextStyle(fontSize: 11, color: LabColors.muted),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'قوانين وثوابت مهمة',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      for (final e in s.$4)
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            e,
                            style: TextStyle(
                              fontSize: 11,
                              color: LabColors.amber,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
