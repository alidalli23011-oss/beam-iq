import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../beam_language.dart';

class IraqiHeritageScreen extends StatefulWidget {
  const IraqiHeritageScreen({super.key});

  @override
  State<IraqiHeritageScreen> createState() => _IraqiHeritageScreenState();
}

class _IraqiHeritageScreenState extends State<IraqiHeritageScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Segmented Toggle Mode: false = Simplified for everyone, true = Engineer Mode
  bool _isEngineerMode = true;

  // ==================== PILLAR A: ASSYRIAN ARCH VS BEAM ====================
  double _archSpan = 4.0; // L (meters)
  double _archRise = 1.6; // f (meters)
  double _archLoad = 20.0; // w (kN/m)

  // ==================== PILLAR B: SUMERIAN ZIGGURAT ====================
  double _zigguratBaseWidth = 60.0; // B (meters)
  final double _zigguratBaseLength = 45.0; // L (meters)
  double _zigguratHeight = 30.0; // H (meters)
  int _zigguratTiersCount = 3; // Number of tiers
  final double _masonryDensity = 19.5; // kN/m³

  // ==================== PILLAR C: BABYLONIAN CANAL ====================
  double _canalSlopePercent = 0.25; // Slope (%)

  // ==================== PILLAR D: QUIZ CHALLENGE ====================
  int _currentQuestionIndex = 0;
  final List<int?> _userQuizAnswers = [null, null, null, null];
  bool _quizCompleted = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = BeamLanguageScope.isArabicOf(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Custom Heritage Palette
    final bgColor = isDark ? const Color(0xFF0E1117) : const Color(0xFFF5F7FA);
    final cardColor = isDark ? const Color(0xFF151B26) : const Color(0xFFFFFFFF);
    final subCardColor = isDark ? const Color(0xFF1C2433) : const Color(0xFFF1F5F9);
    final borderColor = isDark ? const Color(0xFF2A364F) : const Color(0xFFE2E8F0);

    final terracottaColor = isDark ? const Color(0xFFC86D44) : const Color(0xFFB85930);
    final lapisColor = isDark ? const Color(0xFF2E64A8) : const Color(0xFF255491);
    final sandGoldColor = isDark ? const Color(0xFFD8A85C) : const Color(0xFFB8860B);
    final textColor = isDark ? const Color(0xFFE6EDF3) : const Color(0xFF0F172A);
    final mutedTextColor = isDark ? const Color(0xFF9DA8B9) : const Color(0xFF64748B);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: terracottaColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.account_balance_rounded, color: terracottaColor, size: 22),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isArabic
                        ? 'هندسة بلاد الرافدين التراثية'
                        : 'Mesopotamian Heritage Engineering',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  Text(
                    isArabic
                        ? 'الإرث الإنشائي الآشوري، السومري، والبابلي'
                        : 'Assyrian, Sumerian & Babylonian Structural Legacy',
                    style: TextStyle(fontSize: 10, color: mutedTextColor),
                  ),
                ],
              ),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(104),
          child: Column(
            children: [
              // 1. Audience Segmented Toggle Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                child: Container(
                  height: 40,
                  decoration: BoxDecoration(
                    color: subCardColor,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: borderColor),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _isEngineerMode = false),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            decoration: BoxDecoration(
                              color: !_isEngineerMode ? terracottaColor : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            alignment: Alignment.center,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.auto_stories_rounded,
                                  size: 15,
                                  color: !_isEngineerMode ? Colors.white : mutedTextColor,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  isArabic ? 'مبسّط للجميع' : 'Simplified',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: !_isEngineerMode
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                    color: !_isEngineerMode ? Colors.white : mutedTextColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _isEngineerMode = true),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            decoration: BoxDecoration(
                              color: _isEngineerMode ? lapisColor : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            alignment: Alignment.center,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.engineering_rounded,
                                  size: 15,
                                  color: _isEngineerMode ? Colors.white : mutedTextColor,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  isArabic ? 'وضع المهندس' : 'Engineer Mode',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: _isEngineerMode
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                    color: _isEngineerMode ? Colors.white : mutedTextColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // 2. TabBar
              TabBar(
                controller: _tabController,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                labelColor: terracottaColor,
                unselectedLabelColor: mutedTextColor,
                indicatorColor: terracottaColor,
                indicatorWeight: 3,
                tabs: [
                  Tab(
                    icon: const Icon(Icons.castle_rounded, size: 18),
                    text: isArabic ? '🏛️ المحور الآشوري' : '🏛️ Assyrian Arch',
                  ),
                  Tab(
                    icon: const Icon(Icons.account_balance_rounded, size: 18),
                    text: isArabic ? '🛕 المحور السومري' : '🛕 Sumerian Ziggurat',
                  ),
                  Tab(
                    icon: const Icon(Icons.water_drop_rounded, size: 18),
                    text: isArabic ? '🧱 البابلي والمواد' : '🧱 Babylonian Canal',
                  ),
                  Tab(
                    icon: const Icon(Icons.quiz_rounded, size: 18),
                    text: isArabic ? '🧩 تحدي ذكاء الهندسة' : '🧩 Heritage Quiz',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAssyrianTab(isArabic, isDark, cardColor, subCardColor, borderColor, terracottaColor, lapisColor, sandGoldColor, textColor, mutedTextColor),
          _buildSumerianTab(isArabic, isDark, cardColor, subCardColor, borderColor, terracottaColor, lapisColor, sandGoldColor, textColor, mutedTextColor),
          _buildBabylonianMaterialsTab(isArabic, isDark, cardColor, subCardColor, borderColor, terracottaColor, lapisColor, sandGoldColor, textColor, mutedTextColor),
          _buildQuizTab(isArabic, isDark, cardColor, subCardColor, borderColor, terracottaColor, lapisColor, sandGoldColor, textColor, mutedTextColor),
        ],
      ),
    );
  }

  // =========================================================================
  // PILLAR A: ASSYRIAN ARCH MODULE (البطاقة الأبرز - المحور الآشوري)
  // =========================================================================
  Widget _buildAssyrianTab(
    bool isArabic,
    bool isDark,
    Color cardColor,
    Color subCardColor,
    Color borderColor,
    Color terracottaColor,
    Color lapisColor,
    Color sandGoldColor,
    Color textColor,
    Color mutedTextColor,
  ) {
    // Arch horizontal thrust equation: H = (w * L^2) / (8 * f)
    double w = _archLoad;
    double L = _archSpan;
    double f = _archRise;
    double H = (w * math.pow(L, 2)) / (8 * f);
    double V = (w * L) / 2;
    double R = math.sqrt(H * H + V * V);
    double straightBeamMaxMoment = (w * math.pow(L, 2)) / 8;

    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1050),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Hero Feature Card: The Assyrian Genius
              _buildFeatureBanner(
                title: isArabic
                    ? 'العبقرية الإنشائية الآشورية: أقواس نينوى وقناة جروان'
                    : 'Assyrian Structural Genius: Nineveh Vaults & Jerwan Aqueduct',
                subtitle: isArabic
                    ? 'أول من أتقن بناء العقود القوسية الحاملة والقنوات الهيدروليكية المعلقة بالجاذبية (700 ق.م).'
                    : 'Pioneers of structural brick arches and gravity-flow aqueduct bridge vaults (700 BC).',
                icon: Icons.castle_rounded,
                terracottaColor: terracottaColor,
                sandGoldColor: sandGoldColor,
                cardColor: cardColor,
                borderColor: borderColor,
                textColor: textColor,
              ),
              const SizedBox(height: 14),

              // 3 Historic Points (Cards)
              LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth > 750;
                  final cards = [
                    _buildPillarFactCard(
                      icon: Icons.architecture_rounded,
                      title: isArabic ? '1. أقواس بوابات نينوى وخورساباد' : '1. Nineveh & Khorsabad Gate Arches',
                      description: _isEngineerMode
                          ? (isArabic
                              ? 'إلغاء عزم الانحناء Flexural Moment وتحويل القوى بالكامل إلى ضغط محوري Pure Compression (H = w L² / 8 f) مناسب للآجر والطابوق.'
                              : 'Eliminates flexural bending moments, converting load into pure axial compression suitable for unreinforced brick masonry.')
                          : (isArabic
                              ? 'ابتكر الآشوريون الأقواس الدائرية لرفع أسقف البوابات الضخمة دون أن تنكسر من الوسط كالسقوف الخشبية.'
                              : 'Assyrian engineers used curved arches so heavy gate roofs push downwards without cracking in the middle.'),
                      color: terracottaColor,
                      cardColor: subCardColor,
                      borderColor: borderColor,
                      textColor: textColor,
                      mutedTextColor: mutedTextColor,
                    ),
                    _buildPillarFactCard(
                      icon: Icons.water_rounded,
                      title: isArabic ? '2. قناة جروان المائية (Jerwan Aqueduct)' : '2. Jerwan Aqueduct (690 BC)',
                      description: _isEngineerMode
                          ? (isArabic
                              ? 'أقدم جسر مائي في التاريخ بناه الملك سنحاريب بنقل 50 كم بالانحدار المستمر Gravity Flow فوق 5 أقواس حجرية ضخمة.'
                              : 'World’s oldest aqueduct bridge built by King Sennacherib, maintaining continuous hydraulic slope over stone vault arches.')
                          : (isArabic
                              ? 'جسر مائي ينقل المياه النظيفة لمدينة نينوى بالانحدار الطبيعي عبر الوديان دون الحاجة لمضخات.'
                              : 'Aqueduct bridge conveying fresh water to Nineveh by natural downhill slope over valleys without pumps.'),
                      color: lapisColor,
                      cardColor: subCardColor,
                      borderColor: borderColor,
                      textColor: textColor,
                      mutedTextColor: mutedTextColor,
                    ),
                    _buildPillarFactCard(
                      icon: Icons.foundation_rounded,
                      title: isArabic ? '3. أقبية التصريف وأسس اللاماسو' : '3. Drainage Vaults & Lamassu Foundations',
                      description: _isEngineerMode
                          ? (isArabic
                              ? 'شبكات مجاري زاوية تحت الأرض وقواعد انتشارية عميقة (Spread Footings) لمنع الهبوط التفاضلي التفاضلي لتماثيل اللاماسو (30 طناً).'
                              : 'Underground brick drainage vaults and deep stone platforms preventing differential settlement under 30-ton Lamassu colossi.')
                          : (isArabic
                              ? 'شبكات تصريف مياه تحت القصور وقواعد صخرية ضخمة تمنع انغراس تماثيل الثيران المجنحة الثقيلة في الأرض.'
                              : 'Underground drainage beneath palaces and massive stone foundation pads keeping heavy winged bulls stable.'),
                      color: sandGoldColor,
                      cardColor: subCardColor,
                      borderColor: borderColor,
                      textColor: textColor,
                      mutedTextColor: mutedTextColor,
                    ),
                  ];

                  return isWide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: cards.map((c) => Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: c))).toList(),
                        )
                      : Column(children: cards.map((c) => Padding(padding: const EdgeInsets.only(bottom: 10), child: c)).toList());
                },
              ),
              const SizedBox(height: 16),

              // Interactive Simulator: Arch vs Straight Beam
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.compare_arrows_rounded, color: terracottaColor, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              isArabic
                                  ? 'محاكي المقارنة: (قوس آشوري) مقابل (جسر مستقيم)'
                                  : 'Simulator: Assyrian Arch vs Straight Beam Bridge',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                          ],
                        ),
                        _buildEducationalBadge(isArabic, sandGoldColor),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Sliders and Results
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final isWide = constraints.maxWidth > 700;
                        return isWide
                            ? Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    flex: 5,
                                    child: _buildArchControls(isArabic, terracottaColor, lapisColor, sandGoldColor, textColor, mutedTextColor),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    flex: 5,
                                    child: _buildArchCalculations(
                                      isArabic,
                                      H,
                                      V,
                                      R,
                                      straightBeamMaxMoment,
                                      terracottaColor,
                                      lapisColor,
                                      sandGoldColor,
                                      textColor,
                                      subCardColor,
                                      borderColor,
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                children: [
                                  _buildArchControls(isArabic, terracottaColor, lapisColor, sandGoldColor, textColor, mutedTextColor),
                                  const SizedBox(height: 14),
                                  _buildArchCalculations(
                                    isArabic,
                                    H,
                                    V,
                                    R,
                                    straightBeamMaxMoment,
                                    terracottaColor,
                                    lapisColor,
                                    sandGoldColor,
                                    textColor,
                                    subCardColor,
                                    borderColor,
                                  ),
                                ],
                              );
                      },
                    ),
                    const SizedBox(height: 16),

                    // Custom Painter: Arch vs Beam Visual Comparison
                    Container(
                      height: 290,
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: subCardColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: borderColor),
                      ),
                      child: CustomPaint(
                        size: Size.infinite,
                        painter: AssyrianArchBeamPainter(
                          span: _archSpan,
                          rise: _archRise,
                          load: _archLoad,
                          thrustH: H,
                          isEngineerMode: _isEngineerMode,
                          isDark: isDark,
                          terracottaColor: terracottaColor,
                          lapisColor: lapisColor,
                          sandGoldColor: sandGoldColor,
                        ),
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

  Widget _buildArchControls(
    bool isArabic,
    Color terracottaColor,
    Color lapisColor,
    Color sandGoldColor,
    Color textColor,
    Color mutedTextColor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSliderTile(
          label: isArabic ? 'الحمل الموزع w (kN/m)' : 'Uniform Load w (kN/m)',
          value: _archLoad,
          min: 5.0,
          max: 50.0,
          unit: 'kN/m',
          activeColor: terracottaColor,
          onChanged: (v) => setState(() => _archLoad = v),
        ),
        _buildSliderTile(
          label: isArabic ? 'ارتفاع القوس f (Rise m)' : 'Arch Rise f (m)',
          value: _archRise,
          min: 0.5,
          max: 3.0,
          unit: 'm',
          activeColor: sandGoldColor,
          onChanged: (v) => setState(() => _archRise = v),
        ),
        _buildSliderTile(
          label: isArabic ? 'فضاء المجسر L (Span m) (ثابت)' : 'Span L (m) (Fixed)',
          value: _archSpan,
          min: 2.0,
          max: 8.0,
          unit: 'm',
          activeColor: lapisColor,
          onChanged: (v) => setState(() => _archSpan = v),
        ),
      ],
    );
  }

  Widget _buildArchCalculations(
    bool isArabic,
    double H,
    double V,
    double R,
    double M,
    Color terracottaColor,
    Color lapisColor,
    Color sandGoldColor,
    Color textColor,
    Color subCardColor,
    Color borderColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: subCardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isArabic ? 'نتائج التحليل الإنشائي:' : 'Analysis Results:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: textColor),
              ),
              if (_isEngineerMode)
                Text(
                  'H = (w·L²)/(8f)',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: sandGoldColor),
                ),
            ],
          ),
          const SizedBox(height: 10),
          _buildMetricBadge(
            label: isArabic ? 'الدفع الأفقي القوسي H (Thrust)' : 'Horizontal Thrust H',
            value: '${H.toStringAsFixed(1)} kN',
            color: terracottaColor,
          ),
          _buildMetricBadge(
            label: isArabic ? 'رد الفعل الرأسي V' : 'Vertical Reaction V',
            value: '${V.toStringAsFixed(1)} kN',
            color: lapisColor,
          ),
          _buildMetricBadge(
            label: isArabic ? 'عزم الانحناء للجسر المستقيم M' : 'Straight Beam Max Moment M',
            value: '${M.toStringAsFixed(1)} kN·m (منطقة شد!)',
            color: Colors.redAccent,
          ),
          const Divider(height: 16),
          // Dynamic Insight Box
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: (H > 35 ? Colors.orange : lapisColor).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  _archRise > 1.2 ? Icons.thumb_up_rounded : Icons.info_outline_rounded,
                  size: 18,
                  color: _archRise > 1.2 ? Colors.green : sandGoldColor,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isArabic
                        ? (_archRise > 1.2
                            ? 'ارتفاع القوس مناسب: يقل الدفع الأفقي H على الجدران وتنتقل القوى بسلاسة للأسفل.'
                            : 'ارتفاع القوس منخفض: ينشأ دفع أفقي عالي H يتطلب جدراناً جانبية سميكة جداً لمنع الانقلاب.')
                        : (_archRise > 1.2
                            ? 'Optimal arch rise: Low horizontal thrust H on side walls.'
                            : 'Low arch rise: High thrust H requires thick side abutment walls to resist overturning.'),
                    style: TextStyle(fontSize: 11, height: 1.4, color: textColor),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // PILLAR B: SUMERIAN ZIGGURAT MODULE (المحور السومري - زقورة أور)
  // =========================================================================
  Widget _buildSumerianTab(
    bool isArabic,
    bool isDark,
    Color cardColor,
    Color subCardColor,
    Color borderColor,
    Color terracottaColor,
    Color lapisColor,
    Color sandGoldColor,
    Color textColor,
    Color mutedTextColor,
  ) {
    // Stepped tier geometry & weight calculation
    double tierHeight = _zigguratHeight / _zigguratTiersCount;
    double totalVolume = 0;
    List<double> tierAreas = [];
    List<double> tierWeights = [];

    for (int i = 0; i < _zigguratTiersCount; i++) {
      double scale = 1.0 - (i * 0.20);
      double w = _zigguratBaseWidth * scale;
      double l = _zigguratBaseLength * scale;
      double area = w * l;
      double vol = area * tierHeight;
      double weight = vol * _masonryDensity;
      totalVolume += vol;
      tierAreas.add(area);
      tierWeights.add(weight);
    }

    double totalWeight = totalVolume * _masonryDensity; // kN
    double baseArea = _zigguratBaseWidth * _zigguratBaseLength; // m²
    double soilStress = totalWeight / baseArea; // kPa (kN/m²)

    // Comparison vertical wall tower stress
    double straightWallVolume = _zigguratBaseWidth * _zigguratBaseLength * _zigguratHeight;
    double straightWallWeight = straightWallVolume * _masonryDensity;
    double straightWallSoilStress = straightWallWeight / baseArea;

    // Stress Status
    Color stressColor = Colors.green;
    String stressLabel = isArabic ? 'آمن للتربة الطينية' : 'Safe for alluvial soil';
    if (soilStress > 350) {
      stressColor = Colors.redAccent;
      stressLabel = isArabic ? 'إجهاد مرتفع جداً (خطر)' : 'High stress (Risk)';
    } else if (soilStress > 200) {
      stressColor = sandGoldColor;
      stressLabel = isArabic ? 'متوسط - يتطلب ركائز' : 'Moderate stress';
    }

    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1050),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildFeatureBanner(
                title: isArabic
                    ? 'الزقورات السومرية (زقورة أور 2100 ق.م): توزيع الأحمال والآجر'
                    : 'Sumerian Ziggurats (Ur Ziggurat 2100 BC): Mass & Stress Distribution',
                subtitle: isArabic
                    ? 'الهندسة السومرية التي قاومت آلاف السنين بفضل التدرج الهرمي، غلاف الآجر والقير، وثقوب تصريف المياه.'
                    : 'Enduring Sumerian engineering via stepped tiers, bitumen brick casing, and internal weep holes.',
                icon: Icons.account_balance_rounded,
                terracottaColor: terracottaColor,
                sandGoldColor: sandGoldColor,
                cardColor: cardColor,
                borderColor: borderColor,
                textColor: textColor,
              ),
              const SizedBox(height: 14),

              // 3 Historic Sumerian Innovations
              LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth > 750;
                  final cards = [
                    _buildPillarFactCard(
                      icon: Icons.layers_rounded,
                      title: isArabic ? '1. التدرج الهرمي للمصاطب' : '1. Stepped Pyramid Geometry',
                      description: _isEngineerMode
                          ? (isArabic
                              ? 'تخفيض إجهاد ملامسة التربة q = P/A وتجنب الانهيار القصي الصاف Shear Failure بتوسيع مساحة القاعدة.'
                              : 'Reduces soil contact pressure q = P/A and prevents base shear failure by expanding contact area.')
                          : (isArabic
                              ? 'شكل المصاطب يوزع وزن الزقورة الضخم كالأقدام العريضة لمنع غرس المعبد في التربة الطينية.'
                              : 'Stepped tiers act like snowshoes, spreading weight to prevent sinking into mud.'),
                      color: terracottaColor,
                      cardColor: subCardColor,
                      borderColor: borderColor,
                      textColor: textColor,
                      mutedTextColor: mutedTextColor,
                    ),
                    _buildPillarFactCard(
                      icon: Icons.shield_rounded,
                      title: isArabic ? '2. غلاف الآجر والملاط الإسفلتي' : '2. Baked Brick & Bitumen Shell',
                      description: _isEngineerMode
                          ? (isArabic
                              ? 'قطاع إنشائي مركب Composite System: نواة اللبن الطيني محاطة بجدار حماية من الآجر المفخور بملاط القير الطبيعي.'
                              : 'Composite structural design: inner mudbrick core enclosed in kiln-fired brick shell laid in bitumen mortar.')
                          : (isArabic
                              ? 'حماية الطين الداخلي بطابوق محروق صلب ومطلي بالقير لمنع تآكله بالأمطار والفيضانات.'
                              : 'Protects inner soft mudbricks with waterproof bitumen-coated fired brick casing.'),
                      color: lapisColor,
                      cardColor: subCardColor,
                      borderColor: borderColor,
                      textColor: textColor,
                      mutedTextColor: mutedTextColor,
                    ),
                    _buildPillarFactCard(
                      icon: Icons.invert_colors_rounded,
                      title: isArabic ? '3. ثقوب التصريف (Weep Holes)' : '3. Weep Holes Drainage Matrix',
                      description: _isEngineerMode
                          ? (isArabic
                              ? 'تصريف ضغط الماء المسامي Pore Water Pressure وتنفيس الرطوبة المحتبسة داخل نواة اللبن لتجنب الانتفاخ.'
                              : 'Discharges trapped pore water pressure within mudbrick core to prevent lateral swelling.')
                          : (isArabic
                              ? 'ثقوب متفرقة في الجدران لتخريج الرطوبة المحتبسة بالداخل حتى لا ينتفخ الجدار وينهار.'
                              : 'Grid of wall holes releasing internal moisture to stop inner mud swelling and collapse.'),
                      color: sandGoldColor,
                      cardColor: subCardColor,
                      borderColor: borderColor,
                      textColor: textColor,
                      mutedTextColor: mutedTextColor,
                    ),
                  ];

                  return isWide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: cards.map((c) => Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: c))).toList(),
                        )
                      : Column(children: cards.map((c) => Padding(padding: const EdgeInsets.only(bottom: 10), child: c)).toList());
                },
              ),
              const SizedBox(height: 16),

              // Interactive Ziggurat Soil Stress Simulator
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.tune_rounded, color: terracottaColor, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              isArabic
                                  ? 'محاكي أبعاد الزقورة وإجهاد التربة (Soil Contact Pressure)'
                                  : 'Simulator: Ziggurat Geometry & Soil Contact Stress',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                          ],
                        ),
                        _buildEducationalBadge(isArabic, sandGoldColor),
                      ],
                    ),
                    const SizedBox(height: 14),

                    LayoutBuilder(
                      builder: (context, constraints) {
                        final isWide = constraints.maxWidth > 700;
                        return isWide
                            ? Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    flex: 5,
                                    child: _buildZigguratControls(isArabic, terracottaColor, lapisColor, sandGoldColor),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    flex: 5,
                                    child: _buildZigguratResultsCard(
                                      isArabic,
                                      totalWeight,
                                      baseArea,
                                      soilStress,
                                      straightWallSoilStress,
                                      stressColor,
                                      stressLabel,
                                      terracottaColor,
                                      lapisColor,
                                      textColor,
                                      subCardColor,
                                      borderColor,
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                children: [
                                  _buildZigguratControls(isArabic, terracottaColor, lapisColor, sandGoldColor),
                                  const SizedBox(height: 14),
                                  _buildZigguratResultsCard(
                                    isArabic,
                                    totalWeight,
                                    baseArea,
                                    soilStress,
                                    straightWallSoilStress,
                                    stressColor,
                                    stressLabel,
                                    terracottaColor,
                                    lapisColor,
                                    textColor,
                                    subCardColor,
                                    borderColor,
                                  ),
                                ],
                              );
                      },
                    ),
                    const SizedBox(height: 16),

                    // Custom Painter: Ziggurat Profile & Soil Stress Bulb
                    Container(
                      height: 300,
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: subCardColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: borderColor),
                      ),
                      child: CustomPaint(
                        size: Size.infinite,
                        painter: ZigguratStressPainter(
                          tiersCount: _zigguratTiersCount,
                          baseWidth: _zigguratBaseWidth,
                          height: _zigguratHeight,
                          soilPressure: soilStress,
                          stressColor: stressColor,
                          isEngineerMode: _isEngineerMode,
                          isDark: isDark,
                          terracottaColor: terracottaColor,
                          lapisColor: lapisColor,
                          sandGoldColor: sandGoldColor,
                        ),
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

  Widget _buildZigguratControls(
    bool isArabic,
    Color terracottaColor,
    Color lapisColor,
    Color sandGoldColor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSliderTile(
          label: isArabic ? 'عرض قاعدة الزقورة B (Base Width m)' : 'Base Width B (m)',
          value: _zigguratBaseWidth,
          min: 20.0,
          max: 90.0,
          unit: 'm',
          activeColor: terracottaColor,
          onChanged: (v) => setState(() => _zigguratBaseWidth = v),
        ),
        _buildSliderTile(
          label: isArabic ? 'الارتفاع الكلي H (Total Height m)' : 'Total Height H (m)',
          value: _zigguratHeight,
          min: 10.0,
          max: 50.0,
          unit: 'm',
          activeColor: sandGoldColor,
          onChanged: (v) => setState(() => _zigguratHeight = v),
        ),
        _buildSliderTile(
          label: isArabic ? 'عدد المصاطب المدرجة (Tiers)' : 'Number of Tiers',
          value: _zigguratTiersCount.toDouble(),
          min: 2.0,
          max: 5.0,
          divisions: 3,
          unit: '',
          activeColor: lapisColor,
          onChanged: (v) => setState(() => _zigguratTiersCount = v.toInt()),
        ),
      ],
    );
  }

  Widget _buildZigguratResultsCard(
    bool isArabic,
    double totalWeight,
    double baseArea,
    double soilStress,
    double straightWallSoilStress,
    Color stressColor,
    String stressLabel,
    Color terracottaColor,
    Color lapisColor,
    Color textColor,
    Color subCardColor,
    Color borderColor,
  ) {
    double reduction = ((1.0 - (soilStress / straightWallSoilStress)) * 100).clamp(0, 100);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: subCardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isArabic ? 'حسابات إجهاد التأسيس:' : 'Foundation Stress Metrics:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: textColor),
              ),
              if (_isEngineerMode)
                Text(
                  'q = P / A',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: terracottaColor),
                ),
            ],
          ),
          const SizedBox(height: 10),
          _buildMetricBadge(
            label: isArabic ? 'الوزن الذاتي الكلي P' : 'Total Mass Weight P',
            value: '${(totalWeight / 1000).toStringAsFixed(1)} MN',
            color: terracottaColor,
          ),
          _buildMetricBadge(
            label: isArabic ? 'مساحة قاعدة التأسيس A' : 'Base Contact Area A',
            value: '${baseArea.toStringAsFixed(0)} m²',
            color: lapisColor,
          ),
          _buildMetricBadge(
            label: isArabic ? 'إجهاد ملامسة التربة q' : 'Soil Contact Pressure q',
            value: '${soilStress.toStringAsFixed(1)} kPa (kN/m²)',
            color: stressColor,
          ),
          const Divider(height: 16),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: stressColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(Icons.pie_chart_outline_rounded, size: 18, color: stressColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isArabic
                        ? 'التدرج الهرمي خفض الإجهاد بنسبة ${reduction.toStringAsFixed(0)}% مقارنة بالمبنى العمودي المباشر. التقييم: $stressLabel'
                        : 'Stepped tiers reduced soil stress by ${reduction.toStringAsFixed(0)}% vs vertical tower. Status: $stressLabel',
                    style: TextStyle(fontSize: 11, height: 1.4, color: textColor),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // PILLAR C: BABYLONIAN & MATERIALS MODULE (المحور البابلي ومواد البناء)
  // =========================================================================
  Widget _buildBabylonianMaterialsTab(
    bool isArabic,
    bool isDark,
    Color cardColor,
    Color subCardColor,
    Color borderColor,
    Color terracottaColor,
    Color lapisColor,
    Color sandGoldColor,
    Color textColor,
    Color mutedTextColor,
  ) {
    // Hydraulics velocity proxy: v = 3.2 * sqrt(Slope%)
    double slope = _canalSlopePercent;
    double velocity = 3.2 * math.sqrt(slope / 100); // m/s
    String canalStatus = '';
    Color statusColor = Colors.green;

    if (velocity < 0.3) {
      statusColor = sandGoldColor;
      canalStatus = isArabic
          ? 'ترسبات وطمي (Siltation): جريان بطيء جداً يتسبب في انسداد القناة بالغرين'
          : 'Siltation: Flow too slow, sediment settles at channel bed';
    } else if (velocity <= 1.2) {
      statusColor = Colors.green;
      canalStatus = isArabic
          ? 'جريان مستقر نقي (Stable Flow): سرعة مثالية تمنع الترسيب والتعرية'
          : 'Stable Flow: Perfect velocity preventing siltation and scour';
    } else {
      statusColor = Colors.redAccent;
      canalStatus = isArabic
          ? 'تعرية وتآكل (Scour & Erosion): سرعة جارفة تتسبب في تدمير ضفاف القناة'
          : 'Scour & Erosion: High velocity eroding channel bed and walls';
    }

    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1050),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildFeatureBanner(
                title: isArabic
                    ? 'المواد الهندسية البابلية والقنوات: القديم ← الحديث'
                    : 'Babylonian Materials & Canal Hydraulics: Ancient vs Modern',
                subtitle: isArabic
                    ? 'ربط الابتكارات البابلية في القير والقصب والآجر المفخور بالحلول الحديثة (DPC والجيوتكستيل).'
                    : 'Connecting ancient Babylonian bitumen, reed mats, and brickwork to modern DPC & Geotextile specs.',
                icon: Icons.water_drop_rounded,
                terracottaColor: terracottaColor,
                sandGoldColor: sandGoldColor,
                cardColor: cardColor,
                borderColor: borderColor,
                textColor: textColor,
              ),
              const SizedBox(height: 14),

              // Responsive Ancient vs Modern Table / Cards
              Text(
                isArabic ? 'مقارنة المواد التراثية بالمواصفات الحديثة:' : 'Ancient Materials vs Modern Equivalents:',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textColor),
              ),
              const SizedBox(height: 10),

              _buildMaterialsComparisonGrid(
                isArabic,
                terracottaColor,
                lapisColor,
                sandGoldColor,
                subCardColor,
                borderColor,
                textColor,
                mutedTextColor,
              ),
              const SizedBox(height: 18),

              // Interactive Canal Slope & Flow Simulator
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.water_rounded, color: lapisColor, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              isArabic
                                  ? 'محاكي انحدار القنوات المائية (Canal Slope & Gravity Flow)'
                                  : 'Simulator: Canal Hydraulics & Gravity Slope',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                          ],
                        ),
                        _buildEducationalBadge(isArabic, sandGoldColor),
                      ],
                    ),
                    const SizedBox(height: 14),

                    _buildSliderTile(
                      label: isArabic ? 'ميل القناة S (Canal Incline %)' : 'Canal Incline Slope S (%)',
                      value: _canalSlopePercent,
                      min: 0.02,
                      max: 1.50,
                      unit: '%',
                      activeColor: lapisColor,
                      onChanged: (v) => setState(() => _canalSlopePercent = v),
                    ),
                    const SizedBox(height: 8),

                    // Metrics & Status Banner
                    Row(
                      children: [
                        Expanded(
                          child: _buildMetricBadge(
                            label: isArabic ? 'سرعة الجريان المحسوبة v' : 'Flow Velocity v',
                            value: '${velocity.toStringAsFixed(2)} m/s',
                            color: lapisColor,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildMetricBadge(
                            label: isArabic ? 'حالة القناة الهيدروليكية' : 'Hydraulic Status',
                            value: canalStatus.split(':')[0],
                            color: statusColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline_rounded, size: 16, color: statusColor),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              canalStatus,
                              style: TextStyle(fontSize: 11, height: 1.3, color: textColor),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Canal Custom Painter
                    Container(
                      height: 250,
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: subCardColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: borderColor),
                      ),
                      child: CustomPaint(
                        size: Size.infinite,
                        painter: CanalFlowPainter(
                          slopePercent: _canalSlopePercent,
                          velocity: velocity,
                          statusColor: statusColor,
                          isEngineerMode: _isEngineerMode,
                          isDark: isDark,
                          terracottaColor: terracottaColor,
                          lapisColor: lapisColor,
                          sandGoldColor: sandGoldColor,
                        ),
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

  Widget _buildMaterialsComparisonGrid(
    bool isArabic,
    Color terracottaColor,
    Color lapisColor,
    Color sandGoldColor,
    Color subCardColor,
    Color borderColor,
    Color textColor,
    Color mutedTextColor,
  ) {
    final items = [
      {
        'ancient': isArabic ? 'القير الطبيعي الإسفلتي' : 'Natural Bitumen Binder',
        'modern': isArabic ? 'عازل الرطوبة DPC والبيتومين' : 'DPC Damp-Proof Course & Waterproofing',
        'desc': _isEngineerMode
            ? (isArabic
                ? 'طلاء مانع لنفاذية الماء < 0.5% وملاط مرن بين صفوف الطابوق لمنع التزهير والتعفن.'
                : 'Waterproofing barrier <0.5% absorption, flexible mortar preventing dampness and efflorescence.')
            : (isArabic
                ? 'استخدم البابليون النفط الخام المسكوب كملاط عازل للماء يحمي المباني من الرطوبة والفيضان.'
                : 'Babylonians used raw seep bitumen as a waterproof mortar protecting buildings from dampness.'),
        'icon': Icons.water_drop_rounded,
        'color': terracottaColor,
      },
      {
        'ancient': isArabic ? 'حصر القصب والبواري' : 'Bitumen Reed Mats (Reed Braids)',
        'modern': isArabic ? 'الجيوتكستيل وشبكات التسليح' : 'Geotextiles & Geosynthetics Grid',
        'desc': _isEngineerMode
            ? (isArabic
                ? 'طبقات تسليح شِد أفقي Horizontal Tensile Fabric تمنع تشقق القص والانزلاق بين دورات الطابوق.'
                : 'Horizontal tensile reinforcement fabric preventing shear slipping and cracks between brick layers.')
            : (isArabic
                ? 'وضع حزم القصب المغمورة بالقير كل بضعة صفوف لتربيط الجدران ومنع تشققها.'
                : 'Woven reed mats soaked in bitumen placed between brick rows to bind structure.'),
        'icon': Icons.grid_on_rounded,
        'color': lapisColor,
      },
      {
        'ancient': isArabic ? 'الآجر المفخور البابلي' : 'Babylonian Baked Clay Brick',
        'modern': isArabic ? 'طابوق بناء فئة (أ) IQS No. 25' : 'IQS No. 25 Class A Masonry Brick',
        'desc': _isEngineerMode
            ? (isArabic
                ? 'فحص مقاومة الانضغاط High Compressive Strength تصل إلى > 15 MPa بفضل الكي الحراري العالي.'
                : 'High compressive strength > 15 MPa through high-temperature kiln firing.')
            : (isArabic
                ? 'طابوق صلب مطبوخ بأفران حرارية عادية يتحمل أحمال القصور والأسوار العالية.'
                : 'Hard kiln-baked clay bricks bearing heavy loads of palace walls.'),
        'icon': Icons.square_foot_rounded,
        'color': sandGoldColor,
      },
      {
        'ancient': isArabic ? 'قناطر المياه وقنوات الجريان' : 'Aqueduct Vaults & Canals',
        'modern': isArabic ? 'هيدروليك القنوات المفتوحة (Manning)' : 'Open Channel Hydraulics (Manning)',
        'desc': _isEngineerMode
            ? (isArabic
                ? 'تصميم جريان مستقر بالجاذبية Gravity Flow دون مضخات بمراعاة الانحدار الهيدروليكي السليم.'
                : 'Gravity flow hydraulic design maintaining optimum slope without mechanical pumping.')
            : (isArabic
                ? 'قنوات مائية مائلة بنسبة دقيقة لنقل المياه لمسافات بعيدة دون تجمع الطين.'
                : 'Precisely sloped water channels carrying river water over long distances.'),
        'icon': Icons.waves_rounded,
        'color': Colors.teal,
      },
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 750;
        return isWide
            ? Row(
                children: items.map((item) {
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: _buildMaterialCardItem(item, subCardColor, borderColor, textColor, mutedTextColor),
                    ),
                  );
                }).toList(),
              )
            : Column(
                children: items.map((item) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _buildMaterialCardItem(item, subCardColor, borderColor, textColor, mutedTextColor),
                  );
                }).toList(),
              );
      },
    );
  }

  Widget _buildMaterialCardItem(
    Map<String, dynamic> item,
    Color subCardColor,
    Color borderColor,
    Color textColor,
    Color mutedTextColor,
  ) {
    Color itemColor = item['color'] as Color;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: subCardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(item['icon'] as IconData, color: itemColor, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  item['ancient'] as String,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: itemColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(Icons.arrow_forward_rounded, size: 12, color: mutedTextColor),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  item['modern'] as String,
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: textColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            item['desc'] as String,
            style: TextStyle(fontSize: 10.5, height: 1.4, color: mutedTextColor),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // PILLAR D: QUIZ CHALLENGE MODULE (تحدي ذكاء الهندسة التراثية - 4 أسئلة)
  // =========================================================================
  Widget _buildQuizTab(
    bool isArabic,
    bool isDark,
    Color cardColor,
    Color subCardColor,
    Color borderColor,
    Color terracottaColor,
    Color lapisColor,
    Color sandGoldColor,
    Color textColor,
    Color mutedTextColor,
  ) {
    final questions = _getQuizQuestions(isArabic);
    final currentQ = questions[_currentQuestionIndex];
    int score = 0;
    for (int i = 0; i < questions.length; i++) {
      if (_userQuizAnswers[i] == questions[i]['correct']) {
        score++;
      }
    }

    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildFeatureBanner(
                title: isArabic
                    ? 'اختبر معلوماتك الهندسية التراثية (4 أسئلة تفاعلية)'
                    : 'Interactive Heritage Engineering Challenge (4 Questions)',
                subtitle: isArabic
                    ? 'اختبر فهمك للحلول والابتكارات الإنشائية في نينوى، أور، وبابل.'
                    : 'Test your understanding of structural solutions in Nineveh, Ur, and Babylon.',
                icon: Icons.psychology_rounded,
                terracottaColor: terracottaColor,
                sandGoldColor: sandGoldColor,
                cardColor: cardColor,
                borderColor: borderColor,
                textColor: textColor,
              ),
              const SizedBox(height: 16),

              if (_quizCompleted)
                _buildQuizResultCard(
                  isArabic,
                  score,
                  questions.length,
                  cardColor,
                  subCardColor,
                  borderColor,
                  terracottaColor,
                  lapisColor,
                  sandGoldColor,
                  textColor,
                )
              else
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: borderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Question Step Counter
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: terracottaColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              isArabic
                                  ? 'السؤال ${_currentQuestionIndex + 1} من ${questions.length}'
                                  : 'Question ${_currentQuestionIndex + 1} of ${questions.length}',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: terracottaColor,
                              ),
                            ),
                          ),
                          Text(
                            currentQ['category'] as String,
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: lapisColor),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Question Text
                      Text(
                        currentQ['question'] as String,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          height: 1.4,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Options
                      ...(currentQ['options'] as List<String>).asMap().entries.map((entry) {
                        int index = entry.key;
                        String optionText = entry.value;
                        int? selected = _userQuizAnswers[_currentQuestionIndex];
                        bool isSelected = selected == index;
                        bool isCorrect = index == currentQ['correct'];
                        bool showAnswer = selected != null;

                        Color btnBorder = borderColor;
                        Color btnBg = subCardColor;
                        Color textOptColor = textColor;

                        if (showAnswer) {
                          if (isCorrect) {
                            btnBorder = Colors.green;
                            btnBg = Colors.green.withValues(alpha: 0.15);
                            textOptColor = Colors.green;
                          } else if (isSelected) {
                            btnBorder = Colors.redAccent;
                            btnBg = Colors.redAccent.withValues(alpha: 0.15);
                            textOptColor = Colors.redAccent;
                          }
                        }

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: InkWell(
                            onTap: selected != null
                                ? null
                                : () {
                                    setState(() {
                                      _userQuizAnswers[_currentQuestionIndex] = index;
                                    });
                                  },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: btnBg,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: btnBorder, width: isSelected ? 2 : 1),
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 13,
                                    backgroundColor: showAnswer && isCorrect
                                        ? Colors.green
                                        : (showAnswer && isSelected ? Colors.redAccent : borderColor),
                                    child: Text(
                                      String.fromCharCode(65 + index),
                                      style: const TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      optionText,
                                      style: TextStyle(fontSize: 13, color: textOptColor),
                                    ),
                                  ),
                                  if (showAnswer && isCorrect)
                                    const Icon(Icons.check_circle_rounded, color: Colors.green, size: 20),
                                  if (showAnswer && isSelected && !isCorrect)
                                    const Icon(Icons.cancel_rounded, color: Colors.redAccent, size: 20),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),

                      // Explanation box if answered
                      if (_userQuizAnswers[_currentQuestionIndex] != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: lapisColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: lapisColor.withValues(alpha: 0.3)),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.lightbulb_rounded, color: sandGoldColor, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _isEngineerMode
                                      ? (currentQ['engineerExplanation'] as String)
                                      : (currentQ['simplifiedExplanation'] as String),
                                  style: TextStyle(fontSize: 11.5, height: 1.4, color: textColor),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: terracottaColor,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              onPressed: () {
                                setState(() {
                                  if (_currentQuestionIndex < questions.length - 1) {
                                    _currentQuestionIndex++;
                                  } else {
                                    _quizCompleted = true;
                                  }
                                });
                              },
                              icon: Icon(
                                _currentQuestionIndex == questions.length - 1
                                    ? Icons.emoji_events_rounded
                                    : Icons.arrow_forward_rounded,
                                size: 18,
                              ),
                              label: Text(
                                _currentQuestionIndex == questions.length - 1
                                    ? (isArabic ? 'عرض النتيجة' : 'View Results')
                                    : (isArabic ? 'السؤال التالي' : 'Next Question'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuizResultCard(
    bool isArabic,
    int score,
    int total,
    Color cardColor,
    Color subCardColor,
    Color borderColor,
    Color terracottaColor,
    Color lapisColor,
    Color sandGoldColor,
    Color textColor,
  ) {
    String feedback = isArabic
        ? 'ممتاز! لديك دراية هندسية عالية بإرث بلاد الرافدين الإنشائي.'
        : 'Excellent! You have high structural insights into Mesopotamian heritage.';
    if (score < 3) {
      feedback = isArabic
          ? 'محاولة جيدة! استكشف المحاور السابقة لإتقان الأقواس والزقورات.'
          : 'Good attempt! Explore previous tabs to master ancient arches & ziggurats.';
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Icon(Icons.military_tech_rounded, size: 54, color: sandGoldColor),
          const SizedBox(height: 10),
          Text(
            isArabic ? 'نتيجة تحدي الهندسة التراثية' : 'Heritage Challenge Results',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor),
          ),
          const SizedBox(height: 8),
          Text(
            '$score / $total',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: terracottaColor),
          ),
          const SizedBox(height: 10),
          Text(
            feedback,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, height: 1.4, color: textColor),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: terracottaColor),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              setState(() {
                _currentQuestionIndex = 0;
                for (int i = 0; i < _userQuizAnswers.length; i++) {
                  _userQuizAnswers[i] = null;
                }
                _quizCompleted = false;
              });
            },
            icon: Icon(Icons.replay_rounded, color: terracottaColor),
            label: Text(
              isArabic ? 'إعادة التحدي' : 'Retry Challenge',
              style: TextStyle(color: terracottaColor, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _getQuizQuestions(bool isArabic) {
    return [
      {
        'category': isArabic ? 'السومري - أور' : 'Sumerian - Ur',
        'question': isArabic
            ? 'لماذا أضاف السومريون شبكة ثقوب تصريف (Weep Holes) في الجدران الخارجية لزقورة أور؟'
            : 'Why did Sumerians design a grid of weep holes in Ur Ziggurat outer walls?',
        'options': isArabic
            ? [
                'أ) لتهوية المعبد العلوي فقط.',
                'ب) لتصريف الرطوبة والمياه المحتبسة داخل نواة اللبن لمنع انتفاخ الجدران وتآكلها.',
                'ج) لتخفيف وزن المبنى الكلي.',
                'د) كفتحات للدفاع العسكري.'
              ]
            : [
                'A) For upper temple ventilation only.',
                'B) To discharge trapped pore water from mudbrick core preventing lateral swelling.',
                'C) To reduce total masonry dead weight.',
                'D) As military arrow slits.'
              ],
        'correct': 1,
        'simplifiedExplanation': isArabic
            ? 'تسمح هذه الفتحات بخروج مياه الأمطار والرطوبة المحتبسة داخل الطين، مما يمنع انتفاخ وتفتت الجدران.'
            : 'Weep holes vent out internal moisture, preventing mud bricks from absorbing water and collapsing.',
        'engineerExplanation': isArabic
            ? 'تمنع هذه الفتحات تراكم ضغط الماء المسامي Pore Water Pressure داخل نواة اللبن، مما يحافظ على مقاومة القص Shear Strength.'
            : 'Vents prevent pore water pressure build-up within mudbrick core, preserving shear strength stability.',
      },
      {
        'category': isArabic ? 'الآشوري - جروان' : 'Assyrian - Jerwan',
        'question': isArabic
            ? 'كيف نجح المهندسون الآشوريون في نقل المياه لمسافة 50 كم عبر قناة جروان دون مضخات؟'
            : 'How did Assyrians convey water for 50 km via Jerwan Aqueduct without pumps?',
        'options': isArabic
            ? [
                'أ) باستخدام الضغط الهيدروليكي المغلق.',
                'ب) بالاعتماد الدقيق على الجريان بالانحدار الطبيعي (Gravity Flow) عبر عقود حجرية حاملة.',
                'ج) برفع المياه في صهاريج متحركة.',
                'د) باستخدام عجلات مائية ضخمة.'
              ]
            : [
                'A) Using closed pressurized pipes.',
                'B) Relying on precise continuous gravity flow over arched stone aqueduct bridges.',
                'C) Carrying water in mobile carts.',
                'D) Using massive water wheels.'
              ],
        'correct': 1,
        'simplifiedExplanation': isArabic
            ? 'صممت القناة بميل خفيف ومستمر نحو الأسفل، لتجري المياه بالجاذبية عبر الأقواس الحجرية.'
            : 'Designed with continuous slight downhill slope, water flows purely by gravity over stone arches.',
        'engineerExplanation': isArabic
            ? 'خط انحدار هيدروليكي مستمر Hydraulic Grade Line يحافظ على سرعة جريان متوازنة تمنع الترسيب والتعرية.'
            : 'Maintained continuous Hydraulic Grade Line ensuring self-cleansing velocity without scour.',
      },
      {
        'category': isArabic ? 'الآشوري - نينوى' : 'Assyrian - Nineveh',
        'question': isArabic
            ? 'لماذا فضل الآشوريون بناء العقود والأقواس بدلاً من السقوف المستقيمة في البوابات الضخمة؟'
            : 'Why did Assyrians prefer arched vaults over straight beam lintels for massive gates?',
        'options': isArabic
            ? [
                'أ) لأن القوس يحول إجهادات الشد الضعيفة في الطين والآجر إلى إجهادات انضغاط صافية.',
                'ب) لأن الأقواس أسرع في البناء ولا تحتاج سمنت.',
                'ج) لمجرد المظهر الجمالي.',
                'د) لمنع دخول الطيور.'
              ]
            : [
                'A) Arches convert weak tensile bending stresses into pure axial compression.',
                'B) Arches were faster without mortar.',
                'C) Purely for aesthetic decoration.',
                'D) To block birds.'
              ],
        'correct': 0,
        'simplifiedExplanation': isArabic
            ? 'الطين والآجر يتحملان الانضغاط القوي ولكن ينكسران تحت الشد. القوس ينقل الوزن بأمان للأسفل.'
            : 'Masonry handles compression easily but cracks under tension. Arches direct weight smoothly down.',
        'engineerExplanation': isArabic
            ? 'إلغاء منطقة الشد السفلى Bottom Tensile Zone الموجودة بالجسور المستقيمة، وتحويل المحصلة لخط انضغاط Thrust Line.'
            : 'Eliminates bottom tension zones in straight beams, steering force resultant along arch compressive thrust line.',
      },
      {
        'category': isArabic ? 'البابلي - المواد' : 'Babylonian - Materials',
        'question': isArabic
            ? 'ما هي التقنية البابلية التي تشبه وظيفة شبكات الجيوتكستيل (Geotextiles) الحديثة في تثبيت البناء؟'
            : 'Which Babylonian technique matches modern Geotextiles for structural soil stabilization?',
        'options': isArabic
            ? [
                'أ) وضع طبقات القصب المغمورة بالقير (Bitumen Reed Mats) بين دورات الطابوق.',
                'ب) طلاء الجدران بالدبس والتمر.',
                'ج) استخدام حصى النهر فقط.',
                'د) رش الماء المالح تحت القواعد.'
              ]
            : [
                'A) Interleaving bitumen-soaked reed mats between brick courses.',
                'B) Coating walls in date syrup.',
                'C) Using river gravel only.',
                'D) Sprinkling salt water.'
              ],
        'correct': 0,
        'simplifiedExplanation': isArabic
            ? 'كانت شبكات القصب تعمل كألياف تسليح أفقية تمنع انزلاق الطابوق وتماسك المبنى.'
            : 'Bitumen reed mats acted as horizontal reinforcement layers holding bricks together.',
        'engineerExplanation': isArabic
            ? 'طبقات تسليح شِد أفقي Tensile Reinforcement Sheets تمنع تشققات القص الجانبي وتوزع الأحمال.'
            : 'Acts as horizontal tensile fabric distributing lateral shear loads and bonding masonry blocks.',
      },
    ];
  }

  // =========================================================================
  // HELPER UI WIDGETS
  // =========================================================================
  Widget _buildFeatureBanner({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color terracottaColor,
    required Color sandGoldColor,
    required Color cardColor,
    required Color borderColor,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: terracottaColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: terracottaColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: terracottaColor.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: terracottaColor, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold, color: textColor),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 11.5, height: 1.4, color: textColor.withValues(alpha: 0.8)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPillarFactCard({
    required IconData icon,
    required String title,
    required String description,
    required Color color,
    required Color cardColor,
    required Color borderColor,
    required Color textColor,
    required Color mutedTextColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, color: textColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            description,
            style: TextStyle(fontSize: 11, height: 1.4, color: mutedTextColor),
          ),
        ],
      ),
    );
  }

  Widget _buildEducationalBadge(bool isArabic, Color sandGoldColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: sandGoldColor.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: sandGoldColor.withValues(alpha: 0.4)),
      ),
      child: Text(
        isArabic ? 'نموذج تعليمي تقريبي' : 'Educational Model',
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: sandGoldColor),
      ),
    );
  }

  Widget _buildSliderTile({
    required String label,
    required double value,
    required double min,
    required double max,
    required String unit,
    int? divisions,
    required Color activeColor,
    required ValueChanged<double> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
              Text(
                '${value.toStringAsFixed(divisions != null && divisions == (max - min).toInt() ? 0 : 2)} $unit',
                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: activeColor),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 3,
              activeTrackColor: activeColor,
              thumbColor: activeColor,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
            ),
            child: Slider(
              value: value.clamp(min, max),
              min: min,
              max: max,
              divisions: divisions,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricBadge({
    required String label,
    required String value,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 11.5)),
          Text(
            value,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }
}

// =========================================================================
// CUSTOM PAINTER 1: ASSYRIAN ARCH VS STRAIGHT BEAM PAINTER
// =========================================================================
class AssyrianArchBeamPainter extends CustomPainter {
  final double span;
  final double rise;
  final double load;
  final double thrustH;
  final bool isEngineerMode;
  final bool isDark;
  final Color terracottaColor;
  final Color lapisColor;
  final Color sandGoldColor;

  AssyrianArchBeamPainter({
    required this.span,
    required this.rise,
    required this.load,
    required this.thrustH,
    required this.isEngineerMode,
    required this.isDark,
    required this.terracottaColor,
    required this.lapisColor,
    required this.sandGoldColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final halfH = size.height / 2;

    // TOP HALF: Assyrian Arch
    _drawArch(canvas, Size(size.width, halfH - 10));

    // Divider Line
    final dividerPaint = Paint()
      ..color = (isDark ? Colors.white24 : Colors.black12)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(10, halfH), Offset(size.width - 10, halfH), dividerPaint);

    // BOTTOM HALF: Straight Beam Bridge
    _drawStraightBeam(canvas, Offset(0, halfH + 10), Size(size.width, halfH - 10));
  }

  void _drawArch(Canvas canvas, Size size) {
    final double margin = 45.0;
    final double groundY = size.height - 20;
    final double archWidth = size.width - (margin * 2);
    final double archPixelRise = ((rise / span) * archWidth).clamp(25.0, size.height - 40);

    // Title label
    final textPainter = TextPainter(
      text: TextSpan(
        text: '🏛️ قوس آشوري: ضغط صافٍ (Pure Compression Arch)',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: isDark ? Colors.white70 : Colors.black87,
        ),
      ),
      textDirection: TextDirection.rtl,
    )..layout();
    textPainter.paint(canvas, Offset(margin, 5));

    // Supports
    final supportPaint = Paint()..color = terracottaColor.withValues(alpha: 0.3);
    canvas.drawRect(Rect.fromLTWH(margin - 16, groundY, 25, 18), supportPaint);
    canvas.drawRect(Rect.fromLTWH(size.width - margin - 9, groundY, 25, 18), supportPaint);

    // Arch Path (Parabolic)
    final Path archPath = Path();
    archPath.moveTo(margin, groundY);
    archPath.quadraticBezierTo(
      size.width / 2,
      groundY - (archPixelRise * 2),
      size.width - margin,
      groundY,
    );

    final archPaint = Paint()
      ..color = terracottaColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0;
    canvas.drawPath(archPath, archPaint);

    // Compression arrows along arch (Green/Blue arrows)
    final arrowPaint = Paint()
      ..color = Colors.green
      ..strokeWidth = 2.0;

    int steps = 6;
    for (int i = 1; i < steps; i++) {
      double t = i / steps;
      double x = margin + archWidth * t;
      double y = groundY - (4 * archPixelRise * t * (1 - t));
      canvas.drawCircle(Offset(x, y), 3, arrowPaint);
    }

    // Thrust Vectors H at abutment (Red arrows)
    final thrustPaint = Paint()
      ..color = Colors.redAccent
      ..strokeWidth = 2.5;

    // Left Thrust Arrow H
    canvas.drawLine(Offset(margin, groundY), Offset(margin - 28, groundY), thrustPaint);
    // Right Thrust Arrow H
    canvas.drawLine(Offset(size.width - margin, groundY), Offset(size.width - margin + 28, groundY), thrustPaint);

    final thrustLabel = TextPainter(
      text: TextSpan(
        text: 'H=${thrustH.toStringAsFixed(0)}kN',
        style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: Colors.redAccent),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    thrustLabel.paint(canvas, Offset(margin - 40, groundY - 14));
  }

  void _drawStraightBeam(Canvas canvas, Offset offset, Size size) {
    final double margin = 45.0;
    final double beamY = offset.dy + size.height / 2;
    final double beamWidth = size.width - (margin * 2);

    // Title label
    final textPainter = TextPainter(
      text: TextSpan(
        text: '⚠️ جسر مستقيم: منطقة شد سفلى تتسبب بالانكسار (Tensile Failure)',
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.redAccent),
      ),
      textDirection: TextDirection.rtl,
    )..layout();
    textPainter.paint(canvas, Offset(margin, offset.dy + 2));

    // Beam Rect
    final beamRect = Rect.fromLTWH(margin, beamY - 10, beamWidth, 20);
    // Upper Compression Zone (Blue), Lower Tension Zone (Red)
    final topRect = Rect.fromLTWH(margin, beamY - 10, beamWidth, 10);
    final botRect = Rect.fromLTWH(margin, beamY, beamWidth, 10);

    canvas.drawRect(topRect, Paint()..color = lapisColor.withValues(alpha: 0.3));
    canvas.drawRect(botRect, Paint()..color = Colors.redAccent.withValues(alpha: 0.3));
    canvas.drawRect(
      beamRect,
      Paint()
        ..color = (isDark ? Colors.white30 : Colors.black38)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Cracks under bottom center
    final crackPaint = Paint()
      ..color = Colors.redAccent
      ..strokeWidth = 2.0;

    double midX = size.width / 2;
    canvas.drawLine(Offset(midX - 10, beamY + 10), Offset(midX - 6, beamY + 2), crackPaint);
    canvas.drawLine(Offset(midX, beamY + 10), Offset(midX + 2, beamY + 1), crackPaint);
    canvas.drawLine(Offset(midX + 10, beamY + 10), Offset(midX + 6, beamY + 3), crackPaint);

    // UDL Load arrows pushing down
    final loadPaint = Paint()
      ..color = sandGoldColor
      ..strokeWidth = 1.8;

    for (int i = 0; i <= 6; i++) {
      double x = margin + (beamWidth / 6) * i;
      canvas.drawLine(Offset(x, beamY - 24), Offset(x, beamY - 11), loadPaint);
    }
  }

  @override
  bool shouldRepaint(covariant AssyrianArchBeamPainter oldDelegate) => true;
}

// =========================================================================
// CUSTOM PAINTER 2: SUMERIAN ZIGGURAT PAINTER
// =========================================================================
class ZigguratStressPainter extends CustomPainter {
  final int tiersCount;
  final double baseWidth;
  final double height;
  final double soilPressure;
  final Color stressColor;
  final bool isEngineerMode;
  final bool isDark;
  final Color terracottaColor;
  final Color lapisColor;
  final Color sandGoldColor;

  ZigguratStressPainter({
    required this.tiersCount,
    required this.baseWidth,
    required this.height,
    required this.soilPressure,
    required this.stressColor,
    required this.isEngineerMode,
    required this.isDark,
    required this.terracottaColor,
    required this.lapisColor,
    required this.sandGoldColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double margin = 40.0;
    final double groundY = size.height - 45;
    final double availableWidth = size.width - (margin * 2);
    final double availableHeight = groundY - 30;

    // Ground Line
    final groundPaint = Paint()
      ..color = isDark ? Colors.white30 : Colors.black38
      ..strokeWidth = 2.0;
    canvas.drawLine(Offset(10, groundY), Offset(size.width - 10, groundY), groundPaint);

    // Draw Tiers
    double tierH = availableHeight / tiersCount;
    double currentY = groundY;

    final outerShellPaint = Paint()..color = terracottaColor;
    final innerCorePaint = Paint()..color = terracottaColor.withValues(alpha: 0.35);
    final borderPaint = Paint()
      ..color = terracottaColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;

    for (int i = 0; i < tiersCount; i++) {
      double scale = 1.0 - (i * 0.18);
      double w = availableWidth * scale;
      double left = (size.width - w) / 2;
      double top = currentY - tierH;

      Rect rect = Rect.fromLTWH(left, top, w, tierH);
      canvas.drawRect(rect, innerCorePaint);

      // Draw outer baked brick shell borders
      canvas.drawRect(Rect.fromLTWH(left, top, 8, tierH), outerShellPaint);
      canvas.drawRect(Rect.fromLTWH(left + w - 8, top, 8, tierH), outerShellPaint);
      canvas.drawRect(rect, borderPaint);

      // Draw Weep Holes (dots with tiny blue water droplets exiting)
      final weepPaint = Paint()..color = isDark ? Colors.white70 : Colors.black87;
      final waterPaint = Paint()..color = Colors.lightBlueAccent..strokeWidth = 1.5;

      int weepCount = 3;
      for (int k = 1; k <= weepCount; k++) {
        double holeY = top + (tierH / (weepCount + 1)) * k;
        canvas.drawCircle(Offset(left + 4, holeY), 2.0, weepPaint);
        canvas.drawCircle(Offset(left + w - 4, holeY), 2.0, weepPaint);

        // Water drop vector
        canvas.drawLine(Offset(left, holeY), Offset(left - 5, holeY + 4), waterPaint);
        canvas.drawLine(Offset(left + w, holeY), Offset(left + w + 5, holeY + 4), waterPaint);
      }

      currentY = top;
    }

    // Label Weep Holes
    final weepLabel = TextPainter(
      text: const TextSpan(
        text: '💧 ثقوب تصريف المياه (Weep Holes)',
        style: TextStyle(fontSize: 9.5, color: Colors.lightBlueAccent, fontWeight: FontWeight.bold),
      ),
      textDirection: TextDirection.rtl,
    )..layout();
    weepLabel.paint(canvas, Offset(margin - 10, 10));

    // Draw Soil Stress Pressure Vectors under base
    final arrowPaint = Paint()
      ..color = stressColor
      ..strokeWidth = 2.0;

    double baseLeft = (size.width - availableWidth) / 2;
    int arrowCount = 9;
    double arrowLen = (soilPressure / 15).clamp(10.0, 35.0);

    for (int k = 0; k <= arrowCount; k++) {
      double x = baseLeft + (availableWidth / arrowCount) * k;
      canvas.drawLine(Offset(x, groundY + 2), Offset(x, groundY + 2 + arrowLen), arrowPaint);
    }

    final stressLabelPainter = TextPainter(
      text: TextSpan(
        text: 'q = ${soilPressure.toStringAsFixed(0)} kPa',
        style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: stressColor),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    stressLabelPainter.paint(canvas, Offset(size.width / 2 - 30, groundY + arrowLen + 4));
  }

  @override
  bool shouldRepaint(covariant ZigguratStressPainter oldDelegate) => true;
}

// =========================================================================
// CUSTOM PAINTER 3: BABYLONIAN CANAL FLOW PAINTER
// =========================================================================
class CanalFlowPainter extends CustomPainter {
  final double slopePercent;
  final double velocity;
  final Color statusColor;
  final bool isEngineerMode;
  final bool isDark;
  final Color terracottaColor;
  final Color lapisColor;
  final Color sandGoldColor;

  CanalFlowPainter({
    required this.slopePercent,
    required this.velocity,
    required this.statusColor,
    required this.isEngineerMode,
    required this.isDark,
    required this.terracottaColor,
    required this.lapisColor,
    required this.sandGoldColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double margin = 35.0;
    final double tilt = (slopePercent * 18.0).clamp(2.0, 35.0);

    final double leftY = size.height / 2 - tilt;
    final double rightY = size.height / 2 + tilt;

    // Draw Canal Bed (Stone / Bitumen Lined Channel)
    final canalPaint = Paint()
      ..color = terracottaColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8.0;

    Path canalPath = Path();
    canalPath.moveTo(margin, leftY);
    canalPath.lineTo(size.width - margin, rightY);
    canvas.drawPath(canalPath, canalPaint);

    // Water Layer Path
    final waterPaint = Paint()
      ..color = lapisColor.withValues(alpha: 0.4)
      ..style = PaintingStyle.fill;

    Path waterPath = Path();
    waterPath.moveTo(margin, leftY - 3);
    waterPath.lineTo(size.width - margin, rightY - 3);
    waterPath.lineTo(size.width - margin, rightY - 22);
    waterPath.lineTo(margin, leftY - 22);
    waterPath.close();
    canvas.drawPath(waterPath, waterPaint);

    // Flow Animation Lines or Particle Indicators
    if (velocity < 0.3) {
      // Siltation: Brown mud dots settling at channel bed
      final mudPaint = Paint()..color = const Color(0xFF795548);
      for (int i = 0; i < 12; i++) {
        double t = (i + 1) / 13;
        double x = margin + (size.width - margin * 2) * t;
        double y = leftY + (rightY - leftY) * t - 3;
        canvas.drawCircle(Offset(x, y), 3.5, mudPaint);
      }
    } else if (velocity <= 1.2) {
      // Stable Flow: Smooth Lapis lines
      final flowLinePaint = Paint()
        ..color = lapisColor
        ..strokeWidth = 2.0;
      for (int i = 0; i < 4; i++) {
        double yOff = 8.0 + (i * 4);
        canvas.drawLine(
          Offset(margin + 20, leftY - yOff),
          Offset(size.width - margin - 20, rightY - yOff),
          flowLinePaint,
        );
      }
    } else {
      // Erosion / Scour: Turbulent wave crests + Red splash arrows
      final splashPaint = Paint()
        ..color = Colors.redAccent
        ..strokeWidth = 2.2;
      for (int i = 1; i <= 5; i++) {
        double t = i / 6;
        double x = margin + (size.width - margin * 2) * t;
        double y = leftY + (rightY - leftY) * t - 15;
        canvas.drawLine(Offset(x, y), Offset(x + 12, y - 8), splashPaint);
      }
    }

    // Velocity Label
    final velocityText = TextPainter(
      text: TextSpan(
        text: 'v = ${velocity.toStringAsFixed(2)} m/s (Slope ${slopePercent.toStringAsFixed(2)}%)',
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: statusColor),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    velocityText.paint(canvas, Offset(margin, 10));
  }

  @override
  bool shouldRepaint(covariant CanalFlowPainter oldDelegate) => true;
}
