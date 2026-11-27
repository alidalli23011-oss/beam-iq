import 'package:flutter/material.dart';

import '../lab_theme.dart';
import '../widgets/beam_logo.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return LabPage(
      eyebrow: 'عن المنصة',
      title: 'الهندسة أوضح بالتجربة',
      description:
          'مساحة تعليمية تجمع المفاهيم الإنشائية والرسم الهندسي في أدوات تفاعلية سهلة الوصول.',
      icon: Icons.info_outline_rounded,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: Column(
            children: [
              LabCard(
                padding: const EdgeInsets.all(28),
                child: Column(
                  children: [
                    const BeamLogoWidget(),
                    const SizedBox(height: 16),
                    const Text(
                      'بِيم | Beam منصة تعليمية مجانية لطلاب الهندسة المدنية، تهدف إلى تقريب التحليل الإنشائي والرسم الهندسي من خلال أدوات تفاعلية واضحة تساعد على الفهم والتعلّم بالممارسة.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: LabColors.muted,
                        fontSize: 12,
                        height: 1.8,
                      ),
                    ),
                    const SizedBox(height: 22),
                    const Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 9,
                      runSpacing: 9,
                      children: [
                        _FeatureChip(
                          icon: Icons.functions_rounded,
                          label: 'تحليل إنشائي',
                        ),
                        _FeatureChip(
                          icon: Icons.draw_rounded,
                          label: 'رسم هندسي',
                        ),
                        _FeatureChip(
                          icon: Icons.calculate_rounded,
                          label: 'حسابات دقيقة',
                        ),
                        _FeatureChip(
                          icon: Icons.language_rounded,
                          label: 'واجهة عربية',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 15),
              LabCard(
                padding: const EdgeInsets.all(22),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: LabColors.surfaceRaised,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Icon(
                        Icons.person_outline_rounded,
                        color: LabColors.teal,
                        size: 25,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'البرمجة والتطوير',
                            style: TextStyle(
                              color: LabColors.muted,
                              fontSize: 10,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'علي محمد ثامر',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 3),
                          LtrText(
                            'Ali Mohammed Thamer',
                            style: TextStyle(
                              color: LabColors.teal,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.code_rounded,
                      color: LabColors.muted,
                      size: 19,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                'المخرجات لأغراض تعليمية، ويُنصح بمراجعة خطوات التصميم والمعايير المعتمدة قبل استخدامها في مشروع هندسي فعلي.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: LabColors.muted,
                  fontSize: 10,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureChip extends StatelessWidget {
  const _FeatureChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: LabColors.background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: LabColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: LabColors.teal),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(fontSize: 9, color: LabColors.text),
          ),
        ],
      ),
    );
  }
}
