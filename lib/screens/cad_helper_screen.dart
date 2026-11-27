import 'package:flutter/material.dart';

import '../lab_theme.dart';

class _CadCommand {
  const _CadCommand(this.command, this.alias, this.description, this.category);

  final String command;
  final String alias;
  final String description;
  final String category;
}

class CadHelperPage extends StatefulWidget {
  const CadHelperPage({super.key});

  @override
  State<CadHelperPage> createState() => _CadHelperPageState();
}

class CadCommandSearchPanel extends StatefulWidget {
  const CadCommandSearchPanel({super.key});

  @override
  State<CadCommandSearchPanel> createState() => _CadCommandSearchPanelState();
}

class _CadCommandSearchPanelState extends State<CadCommandSearchPanel> {
  final _query = TextEditingController();

  List<_CadCommand> get _results {
    final query = _query.text.trim().toLowerCase();
    if (query.isEmpty) return _CadHelperPageState._commands.take(10).toList();
    return _CadHelperPageState._commands
        .where(
          (entry) =>
              entry.command.toLowerCase().contains(query) ||
              entry.alias.toLowerCase().contains(query) ||
              entry.description.contains(query),
        )
        .toList();
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LabCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LabSectionTitle(
            title: 'مرجع أوامر AutoCAD',
            subtitle: 'ابحث بالاسم أو الاختصار',
            icon: Icons.terminal_rounded,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _query,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              hintText: 'LINE، OFFSET، قص...',
              prefixIcon: Icon(Icons.search_rounded),
              isDense: true,
            ),
          ),
          const SizedBox(height: 10),
          for (final item in _results)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(
                children: [
                  SizedBox(
                    width: 82,
                    child: LtrText(
                      item.command,
                      style: const TextStyle(
                        color: LabColors.teal,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 38,
                    child: LtrText(
                      item.alias,
                      style: const TextStyle(
                        color: LabColors.amber,
                        fontSize: 9,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      item.description,
                      style: const TextStyle(
                        color: LabColors.muted,
                        fontSize: 9,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (_results.isEmpty)
            const Padding(
              padding: EdgeInsets.all(14),
              child: Text(
                'لا توجد نتائج.',
                style: TextStyle(color: LabColors.muted, fontSize: 10),
              ),
            ),
        ],
      ),
    );
  }
}

class _CadHelperPageState extends State<CadHelperPage> {
  final _search = TextEditingController();

  static const _commands = [
    _CadCommand('LINE', 'L', 'رسم خط مستقيم بين نقطتين.', 'رسم'),
    _CadCommand('POLYLINE', 'PL', 'رسم سلسلة خطوط متصلة كعنصر واحد.', 'رسم'),
    _CadCommand('CIRCLE', 'C', 'رسم دائرة بتحديد المركز ونصف القطر.', 'رسم'),
    _CadCommand('ARC', 'A', 'رسم قوس دائري بثلاث نقاط أو خيارات أخرى.', 'رسم'),
    _CadCommand(
      'RECTANGLE',
      'REC',
      'رسم مستطيل بتحديد زاويتين متقابلتين.',
      'رسم',
    ),
    _CadCommand(
      'OFFSET',
      'O',
      'إنشاء نسخة موازية أو متراكزة بمسافة محددة.',
      'تعديل',
    ),
    _CadCommand('TRIM', 'TR', 'قص أجزاء العناصر عند حدود التقاطع.', 'تعديل'),
    _CadCommand('EXTEND', 'EX', 'تمديد عنصر حتى يصل إلى حدّ محدد.', 'تعديل'),
    _CadCommand(
      'FILLET',
      'F',
      'إنشاء قوس مماس بين عنصرين أو تدوير زاوية.',
      'تعديل',
    ),
    _CadCommand('CHAMFER', 'CHA', 'إنشاء شطفة مستقيمة بين حافتين.', 'تعديل'),
    _CadCommand(
      'MOVE',
      'M',
      'نقل العناصر من نقطة أساس إلى نقطة جديدة.',
      'تعديل',
    ),
    _CadCommand(
      'COPY',
      'CO',
      'نسخ العناصر إلى موضع واحد أو عدة مواضع.',
      'تعديل',
    ),
    _CadCommand('MIRROR', 'MI', 'إنشاء نسخة معكوسة حول محور تحدده.', 'تعديل'),
    _CadCommand('ROTATE', 'RO', 'تدوير العناصر حول نقطة أساس بزاوية.', 'تعديل'),
    _CadCommand(
      'ARRAY',
      'AR',
      'تكرار العناصر ضمن نمط مستطيل أو قطبي.',
      'تعديل',
    ),
    _CadCommand('HATCH', 'H', 'تعبئة منطقة مغلقة بنقش أو تهشير.', 'توضيح'),
    _CadCommand(
      'DIMLINEAR',
      'DLI',
      'إضافة بُعد أفقي أو رأسي بين نقطتين.',
      'أبعاد',
    ),
    _CadCommand('DIMALIGNED', 'DAL', 'إضافة بُعد موازٍ لخط مائل.', 'أبعاد'),
    _CadCommand('DIMRADIUS', 'DRA', 'إظهار نصف قطر قوس أو دائرة.', 'أبعاد'),
    _CadCommand(
      'LAYER',
      'LA',
      'إدارة الطبقات والألوان وأنواع الخطوط.',
      'إعداد',
    ),
    _CadCommand('MATCHPROP', 'MA', 'نسخ خصائص عنصر إلى عناصر أخرى.', 'إعداد'),
    _CadCommand('ZOOM', 'Z', 'تكبير وتصغير طريقة عرض الرسم.', 'عرض'),
    _CadCommand('PAN', 'P', 'تحريك مساحة العرض دون تحريك العناصر.', 'عرض'),
    _CadCommand('OSNAP', 'F3', 'تفعيل الالتقاط الدقيق لنقاط العناصر.', 'دقة'),
  ];

  List<_CadCommand> get _filtered {
    final query = _search.text.trim().toLowerCase();
    if (query.isEmpty) return _commands;
    return _commands.where((entry) {
      return entry.command.toLowerCase().contains(query) ||
          entry.alias.toLowerCase().contains(query) ||
          entry.description.contains(query) ||
          entry.category.contains(query);
    }).toList();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LabPage(
      eyebrow: 'الرسم الهندسي والتوثيق',
      title: 'مساعد الرسم والأوتوكاد',
      description:
          'مرجع عملي لأوامر AutoCAD الأساسية، وأنواع الخطوط، ومبادئ الإسقاط المتعامد للمساقط الهندسية.',
      icon: Icons.draw_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LabCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const LabSectionTitle(
                  title: 'اختصارات وأوامر AutoCAD',
                  subtitle: 'ابحث بالاسم أو الاختصار أو وظيفة الأمر',
                  icon: Icons.terminal_rounded,
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'مثال: LINE أو قص أو TR',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _search.text.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () {
                              _search.clear();
                              setState(() {});
                            },
                            icon: const Icon(Icons.close_rounded),
                          ),
                  ),
                ),
                const SizedBox(height: 14),
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth < 620) {
                      return Column(
                        children: _filtered
                            .map(
                              (command) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: _CommandCard(command: command),
                              ),
                            )
                            .toList(),
                      );
                    }
                    return Column(
                      children: [
                        const _CommandHeader(),
                        const Divider(color: LabColors.border, height: 14),
                        for (final command in _filtered)
                          _CommandRow(command: command),
                      ],
                    );
                  },
                ),
                if (_filtered.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(
                      child: Text(
                        'لا توجد أوامر مطابقة للبحث.',
                        style: TextStyle(color: LabColors.muted),
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                Text(
                  'عدد النتائج: ${_filtered.length}',
                  style: const TextStyle(color: LabColors.muted, fontSize: 10),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 850) {
                return const Column(
                  children: [
                    _LineTypesCard(),
                    SizedBox(height: 15),
                    _OrthographicViewsCard(),
                  ],
                );
              }
              return const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _LineTypesCard()),
                  SizedBox(width: 15),
                  Expanded(child: _OrthographicViewsCard()),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _CommandHeader extends StatelessWidget {
  const _CommandHeader();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        SizedBox(width: 94, child: Text('الأمر', style: _headerStyle)),
        SizedBox(width: 60, child: Text('الاختصار', style: _headerStyle)),
        Expanded(child: Text('الوظيفة', style: _headerStyle)),
        SizedBox(width: 56, child: Text('التصنيف', style: _headerStyle)),
      ],
    );
  }
}

class _CommandRow extends StatelessWidget {
  const _CommandRow({required this.command});

  final _CadCommand command;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: LabColors.border)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 94,
            child: LtrText(
              command.command,
              style: const TextStyle(
                color: LabColors.teal,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          SizedBox(
            width: 60,
            child: LtrText(
              command.alias,
              style: const TextStyle(color: LabColors.amber, fontSize: 10),
            ),
          ),
          Expanded(
            child: Text(
              command.description,
              style: const TextStyle(fontSize: 10, height: 1.5),
            ),
          ),
          SizedBox(
            width: 56,
            child: Text(
              command.category,
              style: const TextStyle(color: LabColors.muted, fontSize: 9),
            ),
          ),
        ],
      ),
    );
  }
}

class _CommandCard extends StatelessWidget {
  const _CommandCard({required this.command});

  final _CadCommand command;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: LabColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: LabColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: LtrText(
                  command.command,
                  style: const TextStyle(
                    color: LabColors.teal,
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                  ),
                ),
              ),
              LtrText(
                command.alias,
                style: const TextStyle(color: LabColors.amber, fontSize: 10),
              ),
              const SizedBox(width: 12),
              Text(
                command.category,
                style: const TextStyle(color: LabColors.muted, fontSize: 9),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            command.description,
            style: const TextStyle(fontSize: 10, height: 1.5),
          ),
        ],
      ),
    );
  }
}

class _LineTypesCard extends StatelessWidget {
  const _LineTypesCard();

  @override
  Widget build(BuildContext context) {
    return LabCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LabSectionTitle(
            title: 'أنواع الخطوط الهندسية',
            subtitle: 'اختيار نوع الخط وسمكه حسب غرض الرسم',
            icon: Icons.linear_scale_rounded,
          ),
          const SizedBox(height: 14),
          const _LineLegend(
            title: 'خط ظاهر Visible',
            description: 'حواف وحدود الأجزاء المرئية — خط متصل وسميك.',
            type: _LineType.visible,
          ),
          const _LineLegend(
            title: 'خط مخفي Hidden',
            description: 'حواف غير مرئية خلف السطح — خط متقطع رفيع.',
            type: _LineType.hidden,
          ),
          const _LineLegend(
            title: 'خط محور Center',
            description: 'محاور تماثل ومراكز الدوائر — خط طويل وقصير بالتناوب.',
            type: _LineType.center,
          ),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: LabColors.background,
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Text(
              'تذكّر: حافظ على تباين واضح بين سماكة خطوط الحدود والخطوط المساعدة وفق مقياس الرسم.',
              style: TextStyle(
                color: LabColors.muted,
                fontSize: 9,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _LineType { visible, hidden, center }

class _LineLegend extends StatelessWidget {
  const _LineLegend({
    required this.title,
    required this.description,
    required this.type,
  });

  final String title;
  final String description;
  final _LineType type;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          SizedBox(
            width: 76,
            height: 20,
            child: CustomPaint(painter: _LineSamplePainter(type)),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  description,
                  style: const TextStyle(
                    color: LabColors.muted,
                    fontSize: 9,
                    height: 1.4,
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

class _LineSamplePainter extends CustomPainter {
  const _LineSamplePainter(this.type);

  final _LineType type;

  @override
  void paint(Canvas canvas, Size size) {
    final color = switch (type) {
      _LineType.visible => LabColors.text,
      _LineType.hidden => LabColors.muted,
      _LineType.center => LabColors.teal,
    };
    final paint = Paint()
      ..color = color
      ..strokeWidth = type == _LineType.visible ? 2.4 : 1.2;
    if (type == _LineType.visible) {
      canvas.drawLine(
        Offset(3, size.height / 2),
        Offset(size.width - 3, size.height / 2),
        paint,
      );
    } else {
      final pattern = type == _LineType.hidden
          ? [5.0, 4.0]
          : [12.0, 4.0, 2.0, 4.0];
      var x = 3.0;
      var index = 0;
      while (x < size.width - 3) {
        final end = (x + pattern[index % pattern.length]).clamp(0, size.width);
        if (index.isEven) {
          canvas.drawLine(
            Offset(x, size.height / 2),
            Offset(end.toDouble(), size.height / 2),
            paint,
          );
        }
        x = end.toDouble();
        index++;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LineSamplePainter oldDelegate) =>
      type != oldDelegate.type;
}

class _OrthographicViewsCard extends StatelessWidget {
  const _OrthographicViewsCard();

  @override
  Widget build(BuildContext context) {
    return LabCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LabSectionTitle(
            title: 'المساقط المتعامدة',
            subtitle: 'Front · Top · Side',
            icon: Icons.view_in_ar_rounded,
          ),
          const SizedBox(height: 10),
          const SizedBox(
            height: 190,
            child: CustomPaint(
              painter: _ViewsPainter(),
              child: SizedBox.expand(),
            ),
          ),
          const _ViewDescription(
            title: 'المسقط الأمامي Front',
            description: 'يعرض العرض والارتفاع من جهة النظر الأمامية.',
          ),
          const _ViewDescription(
            title: 'المسقط العلوي Top',
            description: 'يعرض العرض والعمق عند النظر من الأعلى.',
          ),
          const _ViewDescription(
            title: 'المسقط الجانبي Side',
            description: 'يعرض العمق والارتفاع من الجانب.',
          ),
          const Divider(color: LabColors.border),
          const Text(
            'اربط المساقط بمحاور الإسقاط: العرض مشترك بين الأمامي والعلوي، والارتفاع بين الأمامي والجانبي، والعمق بين العلوي والجانبي.',
            style: TextStyle(color: LabColors.muted, fontSize: 9, height: 1.6),
          ),
        ],
      ),
    );
  }
}

class _ViewsPainter extends CustomPainter {
  const _ViewsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final gap = 22.0;
    final tileWidth = (size.width - gap * 2 - 8) / 3;
    final tileHeight = 112.0;
    final top = 38.0;
    final paint = Paint()
      ..color = LabColors.teal
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final faceFill = Paint()
      ..color = LabColors.teal.withValues(alpha: .08)
      ..style = PaintingStyle.fill;
    final centers = [
      tileWidth / 2,
      tileWidth + gap + tileWidth / 2,
      2 * (tileWidth + gap) + tileWidth / 2,
    ];

    final front = Rect.fromCenter(
      center: Offset(centers[0], top + tileHeight / 2),
      width: tileWidth * .65,
      height: tileHeight * .65,
    );
    canvas.drawRect(front, faceFill);
    canvas.drawRect(front, paint);

    final topView = Rect.fromCenter(
      center: Offset(centers[1], top + tileHeight / 2),
      width: tileWidth * .65,
      height: tileHeight * .36,
    );
    canvas.drawRect(topView, faceFill);
    canvas.drawRect(topView, paint);
    canvas.drawLine(
      Offset(topView.center.dx, topView.top),
      Offset(topView.center.dx, topView.bottom),
      paint,
    );

    final side = Rect.fromCenter(
      center: Offset(centers[2], top + tileHeight / 2),
      width: tileWidth * .38,
      height: tileHeight * .65,
    );
    canvas.drawRect(side, faceFill);
    canvas.drawRect(side, paint);

    _drawLabel(canvas, 'FRONT', Offset(centers[0] - 18, 8));
    _drawLabel(canvas, 'TOP', Offset(centers[1] - 12, 8));
    _drawLabel(canvas, 'SIDE', Offset(centers[2] - 13, 8));
    final guide = Paint()
      ..color = LabColors.border
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(centers[0], front.bottom + 5),
      Offset(centers[0], size.height - 5),
      guide,
    );
  }

  void _drawLabel(Canvas canvas, String text, Offset offset) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: LabColors.muted,
          fontSize: 8,
          fontWeight: FontWeight.w700,
          letterSpacing: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _ViewsPainter oldDelegate) => false;
}

class _ViewDescription extends StatelessWidget {
  const _ViewDescription({required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle_outline_rounded,
            size: 13,
            color: LabColors.teal,
          ),
          const SizedBox(width: 7),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 9, height: 1.4),
                children: [
                  TextSpan(
                    text: '$title — ',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(
                    text: description,
                    style: const TextStyle(color: LabColors.muted),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

const _headerStyle = TextStyle(
  color: LabColors.muted,
  fontSize: 9,
  fontWeight: FontWeight.w700,
);
