import 'package:flutter/material.dart';

abstract final class LabColors {
  static const background = Color(0xFF07111F);
  static const surface = Color(0xFF0B1A2B);
  static const surfaceRaised = Color(0xFF10243A);
  static const border = Color(0xFF1D3A55);
  static const grid = Color(0xFF14304A);
  static const muted = Color(0xFF8AA2B7);
  static const text = Color(0xFFE7F2FC);
  static const teal = Color(0xFF35D8F2);
  static const amber = Color(0xFFFFB84D);
  static const red = Color(0xFFFF7777);
}

final labTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  colorScheme: ColorScheme.fromSeed(
    seedColor: LabColors.teal,
    brightness: Brightness.dark,
    surface: LabColors.surface,
  ),
  scaffoldBackgroundColor: LabColors.background,
  fontFamily: 'Arial',
  textTheme: ThemeData.dark().textTheme.apply(
    bodyColor: LabColors.text,
    displayColor: LabColors.text,
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: LabColors.background,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: LabColors.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: LabColors.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: LabColors.teal, width: 1.4),
    ),
    constraints: const BoxConstraints(minHeight: 48),
  ),
  scrollbarTheme: ScrollbarThemeData(
    thumbColor: WidgetStatePropertyAll(LabColors.teal.withValues(alpha: .55)),
    trackColor: const WidgetStatePropertyAll(LabColors.border),
    radius: const Radius.circular(8),
    thickness: const WidgetStatePropertyAll(4),
  ),
  navigationBarTheme: NavigationBarThemeData(
    labelTextStyle: WidgetStateProperty.resolveWith(
      (states) => TextStyle(
        fontSize: 9,
        fontWeight: states.contains(WidgetState.selected)
            ? FontWeight.w700
            : FontWeight.w500,
      ),
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size(48, 48),
      tapTargetSize: MaterialTapTargetSize.padded,
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      minimumSize: const Size(48, 48),
      tapTargetSize: MaterialTapTargetSize.padded,
    ),
  ),
);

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
  });

  final String eyebrow;
  final String title;
  final String description;
  final Widget child;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final mobile = MediaQuery.sizeOf(context).width < 650;
    return Stack(
      children: [
        const Positioned.fill(
          child: CustomPaint(painter: BlueprintGridPainter()),
        ),
        SingleChildScrollView(
          key: const ValueKey('lab-page-scroll'),
          physics: const BouncingScrollPhysics(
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
                              style: const TextStyle(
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
                    style: const TextStyle(
                      color: LabColors.muted,
                      fontSize: 12,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 22),
                  child,
                  const SizedBox(height: 30),
                  const Wrap(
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
  bool shouldRepaint(covariant BlueprintGridPainter oldDelegate) => false;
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
                Text(
                  subtitle!,
                  style: const TextStyle(fontSize: 10, color: LabColors.muted),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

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
        style: style,
      ),
    );
  }
}

String fmtNumber(double value, {int precision = 2}) =>
    value.toStringAsFixed(precision).replaceFirst(RegExp(r'\.?0+$'), '');
