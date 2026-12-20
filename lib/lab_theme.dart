import 'package:flutter/material.dart';

abstract final class LabColors {
  static bool lightMode = false;

  static Color get background =>
      lightMode ? const Color(0xFFF4F7FA) : const Color(0xFF07111F);
  static Color get surface =>
      lightMode ? const Color(0xFFFFFFFF) : const Color(0xFF0B1A2B);
  static Color get surfaceRaised =>
      lightMode ? const Color(0xFFFFFFFF) : const Color(0xFF10243A);
  static Color get border =>
      lightMode ? const Color(0xFFCBD5E1) : const Color(0xFF1D3A55);
  static Color get grid =>
      lightMode ? const Color(0xFFE2E8F0) : const Color(0xFF14304A);
  static Color get muted =>
      lightMode ? const Color(0xFF64748B) : const Color(0xFF8AA2B7);
  static Color get text =>
      lightMode ? const Color(0xFF0F172A) : const Color(0xFFE7F2FC);
  static Color get teal =>
      lightMode ? const Color(0xFF0284C7) : const Color(0xFF35D8F2);
  static Color get amber =>
      lightMode ? const Color(0xFFEA580C) : const Color(0xFFFFB84D);
  static Color get red =>
      lightMode ? const Color(0xFFB91C1C) : const Color(0xFFFF7777);
  static Color get selectedBlue =>
      lightMode ? const Color(0xFFE0F2FE) : teal.withValues(alpha: .1);
  static Color get selectedOrange =>
      lightMode ? const Color(0xFFFFEDD5) : amber.withValues(alpha: .1);
  static Color get input => lightMode ? const Color(0xFFF8FAFC) : background;
}

@immutable
class LabPalette extends ThemeExtension<LabPalette> {
  const LabPalette({
    required this.background,
    required this.surface,
    required this.border,
    required this.grid,
    required this.muted,
    required this.text,
    required this.primary,
    required this.accent,
    required this.danger,
    required this.input,
  });

  final Color background, surface, border, grid, muted, text;
  final Color primary, accent, danger, input;

  @override
  LabPalette copyWith({
    Color? background,
    Color? surface,
    Color? border,
    Color? grid,
    Color? muted,
    Color? text,
    Color? primary,
    Color? accent,
    Color? danger,
    Color? input,
  }) => LabPalette(
    background: background ?? this.background,
    surface: surface ?? this.surface,
    border: border ?? this.border,
    grid: grid ?? this.grid,
    muted: muted ?? this.muted,
    text: text ?? this.text,
    primary: primary ?? this.primary,
    accent: accent ?? this.accent,
    danger: danger ?? this.danger,
    input: input ?? this.input,
  );

  @override
  LabPalette lerp(covariant LabPalette? other, double t) {
    if (other == null) return this;
    return LabPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      border: Color.lerp(border, other.border, t)!,
      grid: Color.lerp(grid, other.grid, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      text: Color.lerp(text, other.text, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      input: Color.lerp(input, other.input, t)!,
    );
  }
}

const darkLabPalette = LabPalette(
  background: Color(0xFF07111F),
  surface: Color(0xFF0B1A2B),
  border: Color(0xFF1D3A55),
  grid: Color(0xFF14304A),
  muted: Color(0xFF8AA2B7),
  text: Color(0xFFE7F2FC),
  primary: Color(0xFF35D8F2),
  accent: Color(0xFFFFB84D),
  danger: Color(0xFFFF7777),
  input: Color(0xFF07111F),
);

const lightLabPalette = LabPalette(
  background: Color(0xFFF4F7FA),
  surface: Color(0xFFFFFFFF),
  border: Color(0xFFCBD5E1),
  grid: Color(0xFFE2E8F0),
  muted: Color(0xFF64748B),
  text: Color(0xFF0F172A),
  primary: Color(0xFF0284C7),
  accent: Color(0xFFEA580C),
  danger: Color(0xFFB91C1C),
  input: Color(0xFFF8FAFC),
);

ThemeData labThemeFor({required bool light}) {
  final palette = light ? lightLabPalette : darkLabPalette;
  final brightness = light ? Brightness.light : Brightness.dark;
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme:
        ColorScheme.fromSeed(
          seedColor: palette.primary,
          brightness: brightness,
          surface: palette.surface,
        ).copyWith(
          primary: palette.primary,
          secondary: palette.accent,
          error: palette.danger,
          onSurface: palette.text,
        ),
    scaffoldBackgroundColor: palette.background,
    canvasColor: palette.surface,
    cardColor: palette.surface,
    dividerColor: palette.border,
    fontFamily: 'Cairo',
    textTheme: (light ? ThemeData.light() : ThemeData.dark()).textTheme.apply(
      bodyColor: palette.text,
      displayColor: palette.text,
      fontFamily: 'Cairo',
    ),
    extensions: [palette],
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: palette.input,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: light ? const Color(0xFF94A3B8) : palette.border,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: light ? const Color(0xFF94A3B8) : palette.border,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: palette.primary, width: 1.6),
      ),
      constraints: const BoxConstraints(minHeight: 48),
      hintStyle: TextStyle(color: palette.muted),
      labelStyle: TextStyle(color: palette.muted),
    ),
    scrollbarTheme: ScrollbarThemeData(
      thumbColor: WidgetStatePropertyAll(
        palette.primary.withValues(alpha: .55),
      ),
      trackColor: WidgetStatePropertyAll(palette.border),
      radius: const Radius.circular(8),
      thickness: const WidgetStatePropertyAll(4),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: palette.surface,
      indicatorColor: light
          ? const Color(0xFFE0F2FE)
          : palette.primary.withValues(alpha: .1),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: palette.surface,
      surfaceTintColor: Colors.transparent,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: palette.surface,
      foregroundColor: palette.text,
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      color: palette.surface,
      surfaceTintColor: Colors.transparent,
      elevation: light ? 1 : 0,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: palette.border),
        borderRadius: BorderRadius.circular(16),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
    ),
  );
}

final labTheme = labThemeFor(light: false);

Widget? clearFieldButton(
  TextEditingController controller,
  VoidCallback onCleared, {
  String tooltip = 'مسح الحقل',
}) {
  if (controller.text.isEmpty) return null;
  return IconButton(
    tooltip: tooltip,
    visualDensity: VisualDensity.compact,
    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
    iconSize: 16,
    onPressed: () {
      controller.clear();
      onCleared();
    },
    icon: const Icon(Icons.close_rounded),
  );
}

class LabPage extends StatelessWidget {
  const LabPage({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.child,
    this.icon = Icons.architecture_rounded,
    this.embedded = false,
  });

  final String eyebrow;
  final String title;
  final String description;
  final Widget child;
  final IconData icon;
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    if (embedded) {
      return child;
    }
    final mobile = MediaQuery.sizeOf(context).width < 650;
    return Stack(
      children: [
        Positioned.fill(child: CustomPaint(painter: BlueprintGridPainter())),
        SingleChildScrollView(
          key: const ValueKey('lab-page-scroll'),
          physics: const ClampingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          padding: EdgeInsets.fromLTRB(
            mobile ? 12 : 20,
            mobile ? 18 : 28,
            mobile ? 12 : 20,
            80,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1240),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: LabColors.teal.withValues(alpha: .1),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Icon(icon, color: LabColors.teal, size: 21),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              eyebrow,
                              style: TextStyle(
                                color: LabColors.teal,
                                fontSize: 10,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 22,
                                height: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    description,
                    maxLines: MediaQuery.sizeOf(context).width < 360 ? 2 : 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: LabColors.muted,
                      fontSize: 12,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 22),
                  child,
                  const SizedBox(height: 30),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    runSpacing: 8,
                    children: [
                      Text(
                        'بِيم | Beam',
                        style: TextStyle(
                          color: LabColors.muted,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'صُنع لطلاب الهندسة المدنية',
                        style: TextStyle(color: LabColors.muted, fontSize: 10),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class BlueprintGridPainter extends CustomPainter {
  const BlueprintGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = LabColors.grid.withValues(alpha: .28)
      ..strokeWidth = .55;
    for (var x = 0.0; x <= size.width; x += 24) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var y = 0.0; y <= size.height; y += 24) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
    final major = Paint()
      ..color = LabColors.teal.withValues(alpha: .045)
      ..strokeWidth = 1;
    for (var x = 0.0; x <= size.width; x += 120) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), major);
    }
    for (var y = 0.0; y <= size.height; y += 120) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), major);
    }
  }

  @override
  bool shouldRepaint(covariant BlueprintGridPainter oldDelegate) => true;
}

class LabCard extends StatelessWidget {
  const LabCard({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          padding ??
          EdgeInsets.all(MediaQuery.sizeOf(context).width < 650 ? 14 : 20),
      decoration: BoxDecoration(
        color: LabColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: LabColors.border),
      ),
      child: child,
    );
  }
}

class LabSectionTitle extends StatelessWidget {
  const LabSectionTitle({
    super.key,
    required this.title,
    this.subtitle,
    this.icon = Icons.tune_rounded,
  });

  final String title;
  final String? subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: LabColors.teal.withValues(alpha: .1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 17, color: LabColors.teal),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 3),
                _isMathematicalNotation(subtitle!)
                    ? LtrText(
                        subtitle!,
                        style: TextStyle(fontSize: 10, color: LabColors.muted),
                      )
                    : Text(
                        subtitle!,
                        style: TextStyle(fontSize: 10, color: LabColors.muted),
                      ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

bool _isMathematicalNotation(String text) =>
    RegExp(r'[=Σσθτγμνφπ√≤≥±∑→×/]').hasMatch(text);

class LtrText extends StatelessWidget {
  const LtrText(
    this.text, {
    super.key,
    this.style,
    this.textAlign = TextAlign.left,
    this.maxLines,
  });

  final String text;
  final TextStyle? style;
  final TextAlign textAlign;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Text(
        text,
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: maxLines == null ? null : TextOverflow.ellipsis,
        style: _isMathematicalNotation(text)
            ? const TextStyle(fontFamily: 'JetBrainsMono').merge(style)
            : style,
      ),
    );
  }
}

String fmtNumber(double value, {int precision = 2}) =>
    value.toStringAsFixed(precision).replaceFirst(RegExp(r'\.?0+$'), '');
