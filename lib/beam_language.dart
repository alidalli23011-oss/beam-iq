import 'package:flutter/widgets.dart';

class BeamLanguageScope extends InheritedWidget {
  const BeamLanguageScope({
    required this.isArabic,
    required super.child,
    super.key,
  });

  final bool isArabic;

  static bool isArabicOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<BeamLanguageScope>()
          ?.isArabic ??
      true;

  @override
  bool updateShouldNotify(BeamLanguageScope oldWidget) =>
      isArabic != oldWidget.isArabic;
}

extension BeamLanguageContext on BuildContext {
  bool get isBeamArabic => BeamLanguageScope.isArabicOf(this);

  String beamText(String arabic, String english) =>
      isBeamArabic ? arabic : english;
}
