import 'package:flutter/material.dart';

import '../beam_language.dart';
import '../lab_theme.dart';
import '../widgets/beam_logo.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return LabPage(
      eyebrow: context.beamText('عن المنصة', 'About Platform'),
      title: context.beamText('عن منصة بِيم | BEAM', 'About BEAM Platform'),
      description: context.beamText(
        'منصة ويب هندسية ذكية ومتكاملة لدعم قطاع البناء وطلبة الهندسة المدنية في العراق — تعمل أونلاين وأوفلاين.',
        'An intelligent and integrated engineering web platform supporting the construction sector and civil engineering students in Iraq — works online and offline.',
      ),
      icon: Icons.info_outline_rounded,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 880),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Main Intro Card
              LabCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const BeamLogoWidget(),
                    const SizedBox(height: 18),
                    Text(
                      context.beamText(
                        'تم تطوير منصة بِيم | BEAM بواسطة علي محمد ثامر دلي لتكون حلاً عملياً ومجانياً يجمع بين أدوات التحليل والتصميم الإنشائي، ومختبرات فحص المواد، والذكاء الاصطناعي في بيئة واحدة سهلة الاستخدام ومصممة خصيصاً لتلائم واقع العمل الهندسي والدراسي في العراق.',
                        'BEAM platform was developed by Ali Mohammed Thamer Dlay to serve as a practical and free solution that combines structural analysis & design tools, material testing labs, and artificial intelligence in a single easy-to-use environment specifically tailored for engineering practice and education in Iraq.',
                      ),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: LabColors.text,
                        fontSize: 13.5,
                        height: 1.8,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: LabColors.surfaceRaised,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: LabColors.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: LabColors.teal.withValues(alpha: .12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.person_rounded,
                              color: LabColors.teal,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.beamText(
                                  'تطوير وبرمجة',
                                  'Development & Programming',
                                ),
                                style: TextStyle(
                                  color: LabColors.muted,
                                  fontSize: 11,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                context.beamText(
                                  'علي محمد ثامر دلي',
                                  'Ali Mohammed Thamer Dlay',
                                ),
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _FeatureChip(
                          icon: Icons.wifi_off_rounded,
                          label: context.beamText(
                            'أوفلاين وأونلاين',
                            'Offline & Online',
                          ),
                        ),
                        _FeatureChip(
                          icon: Icons.verified_rounded,
                          label: context.beamText('IQS & ACI 318M', 'IQS & ACI 318M'),
                        ),
                        _FeatureChip(
                          icon: Icons.auto_awesome_rounded,
                          label: context.beamText('BEAM AI', 'BEAM AI'),
                        ),
                        _FeatureChip(
                          icon: Icons.money_off_rounded,
                          label: context.beamText('مجاني 100%', '100% Free'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Problem Solved Card
              LabCard(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LabSectionTitle(
                      title: context.beamText(
                        'المشكلة التي تعالجها المنصة',
                        'The Problem Solved by the Platform',
                      ),
                      icon: Icons.help_outline_rounded,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      context.beamText(
                        'يواجه طلبة الهندسة والمهندسون الميدانيون في العراق تحديات يومية، أبرزها ضعف الاتصال بالإنترنت داخل مواقع العمل والجامعات، والحاجة إلى أدوات موثوقة وسريعة تدعم المواصفة القياسية العراقية (IQS) والكودات العالمية المعتمدة مثل ACI 318M وASTM وAASHTO باللغة العربية ودون تكاليف باهظة.',
                        'Engineering students and field engineers in Iraq face daily challenges, most notably weak internet connectivity at work sites and universities, along with the need for reliable, fast tools supporting Iraqi Quality Standards (IQS) and international codes like ACI 318M, ASTM, and AASHTO in Arabic without heavy costs.',
                      ),
                      style: TextStyle(
                        color: LabColors.muted,
                        fontSize: 13,
                        height: 1.8,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // AI Role Card
              LabCard(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LabSectionTitle(
                      title: context.beamText(
                        'دور الذكاء الاصطناعي (BEAM AI)',
                        'Role of Artificial Intelligence (BEAM AI)',
                      ),
                      icon: Icons.auto_awesome_rounded,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      context.beamText(
                        'يعمل المساعد الذكي داخل المنصة على:',
                        'The smart assistant inside the platform works to:',
                      ),
                      style: TextStyle(
                        color: LabColors.text,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _BulletItem(
                      text: context.beamText(
                        'قراءة وتحليل صور المسائل الهندسية والمخططات الإنشائية والفحوصات الموقعية.',
                        'Reading and analyzing images of engineering problems, structural drawings, and field tests.',
                      ),
                    ),
                    const SizedBox(height: 8),
                    _BulletItem(
                      text: context.beamText(
                        'تفسير النتائج الإنشائية وتقديم التوصيات الفنية والحلول المنهجية خطوة بخطوة وفق ACI 318M وIQS.',
                        'Interpreting structural results and providing technical recommendations and step-by-step solutions per ACI 318M and IQS.',
                      ),
                    ),
                    const SizedBox(height: 8),
                    _BulletItem(
                      text: context.beamText(
                        'تسريع عملية المراجعة الهندسية والتعليمية (مع التأكيد أن التدقيق والاعتماد الإنشائي النهائي يبقى مسؤولية المهندس المختص).',
                        'Accelerating engineering review and education (emphasizing that final structural verification and approval remains the responsibility of the qualified engineer).',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Main Modules Card
              LabCard(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LabSectionTitle(
                      title: context.beamText(
                        'أبرز الوحدات والأدوات',
                        'Key Modules and Tools',
                      ),
                      icon: Icons.dashboard_customize_rounded,
                    ),
                    const SizedBox(height: 16),
                    _ModuleDetailTile(
                      icon: Icons.show_chart_rounded,
                      title: context.beamText(
                        'التحليل والتصميم الإنشائي',
                        'Structural Analysis & Design',
                      ),
                      description: context.beamText(
                        'حسابات ورسم مخططات القص والعزوم والتسليح ثلاثي الأبعاد واستوديو رسم ثنائي الأبعاد يدعم تصدير ملفات AutoCAD DXF.',
                        'Shear & moment diagram calculations, 3D reinforcement visualization, and a 2D drawing studio supporting AutoCAD DXF export.',
                      ),
                    ),
                    const SizedBox(height: 12),
                    _ModuleDetailTile(
                      icon: Icons.construction_rounded,
                      title: context.beamText(
                        'حقيبة مهندس الموقع ومختبرات الفحص',
                        'Site Toolkit & Testing Labs',
                      ),
                      description: context.beamText(
                        'حساب الكميات والتسعير بالدينار العراقي، وفحوصات المواد المختبرية مع توليد تقارير PDF رسمية جاهزة للطباعة.',
                        'Quantity estimation & pricing in IQD, lab material tests, and generation of official print-ready PDF reports.',
                      ),
                    ),
                    const SizedBox(height: 12),
                    _ModuleDetailTile(
                      icon: Icons.architecture_rounded,
                      title: context.beamText(
                        'الميكانيك الهندسي',
                        'Engineering Statics',
                      ),
                      description: context.beamText(
                        'أدوات تفاعلية مخصصة لطلبة المرحلة الأولى لحل مسائل القوى والعزوم والاتزان خطوة بخطوة.',
                        'Interactive tools for 1st-stage students to solve force, moment, and equilibrium problems step by step.',
                      ),
                    ),
                    const SizedBox(height: 12),
                    _ModuleDetailTile(
                      icon: Icons.account_balance_rounded,
                      title: context.beamText(
                        'التراث الهندسي العراقي',
                        'Iraqi Heritage Engineering',
                      ),
                      description: context.beamText(
                        'محاكيات تفاعلية تدمج الهندسة الحديثة بالإرث المعماري العراقي (الأقواس الآشورية والزقورات السومرية).',
                        'Interactive simulators merging modern engineering with Iraqi architectural heritage (Assyrian arches and Sumerian ziggurats).',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Sustainability & Scalability Card
              LabCard(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LabSectionTitle(
                      title: context.beamText(
                        'الاستدامة وقابلية التوسع',
                        'Sustainability and Scalability',
                      ),
                      icon: Icons.offline_bolt_rounded,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      context.beamText(
                        'صُممت بِيم | BEAM بمعمارية Offline-first لضمان استمرار العمل بدون إنترنت، وهي متاحة مجاناً عبر المتصفح على الهواتف والحواسيب، وقابلة للتوسع مستقبلاً لتخدم المؤسسات الهندسية، المكاتب الاستشارية، والكليات في عموم العراق.',
                        'BEAM is designed with an Offline-first architecture to guarantee uninterrupted operation without internet connectivity. It is freely accessible via browser on mobile devices and computers, and is scalable for future deployment across engineering institutions, consulting offices, and universities throughout Iraq.',
                      ),
                      style: TextStyle(
                        color: LabColors.muted,
                        fontSize: 13,
                        height: 1.8,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BulletItem extends StatelessWidget {
  const _BulletItem({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: LabColors.teal,
              shape: BoxShape.circle,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: LabColors.muted,
              fontSize: 12.5,
              height: 1.7,
            ),
          ),
        ),
      ],
    );
  }
}

class _ModuleDetailTile extends StatelessWidget {
  const _ModuleDetailTile({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: LabColors.surfaceRaised,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: LabColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: LabColors.teal.withValues(alpha: .1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 19, color: LabColors.teal),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    color: LabColors.muted,
                    fontSize: 12,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: LabColors.background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: LabColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: LabColors.teal),
          const SizedBox(width: 7),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: LabColors.text,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
