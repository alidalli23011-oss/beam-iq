typedef NavigationRestoreCallback = void Function();
typedef NavigationStepCallback =
    void Function(
      String arabicLabel,
      String englishLabel,
      int selection,
      NavigationRestoreCallback restore,
    );

class NavigationHistoryEntry {
  const NavigationHistoryEntry({
    required this.arabicLabel,
    required this.englishLabel,
    required this.restore,
  });

  final String arabicLabel;
  final String englishLabel;
  final NavigationRestoreCallback restore;

  String labelFor(bool isArabic) => isArabic ? arabicLabel : englishLabel;
}

class NavigationHistoryController {
  NavigationHistoryController({
    required String arabicHomeLabel,
    required String englishHomeLabel,
    required NavigationRestoreCallback restoreHome,
  }) : _entries = [
         NavigationHistoryEntry(
           arabicLabel: arabicHomeLabel,
           englishLabel: englishHomeLabel,
           restore: restoreHome,
         ),
       ];

  final List<NavigationHistoryEntry> _entries;

  List<NavigationHistoryEntry> get entries =>
      List<NavigationHistoryEntry>.unmodifiable(_entries);

  bool get canGoBack => _entries.length > 1;

  void push({
    required String arabicLabel,
    required String englishLabel,
    required NavigationRestoreCallback restore,
  }) {
    _entries.add(
      NavigationHistoryEntry(
        arabicLabel: arabicLabel,
        englishLabel: englishLabel,
        restore: restore,
      ),
    );
  }

  void stepBack() {
    if (!canGoBack) return;
    _entries.removeLast();
    _entries.last.restore();
  }

  void goTo(int index) {
    if (index < 0 || index >= _entries.length) return;
    if (index == _entries.length - 1) return;
    _entries.removeRange(index + 1, _entries.length);
    _entries.last.restore();
  }
}
