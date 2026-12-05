import 'package:civil_lab/utils/navigation_history_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('breadcrumb path replaces sibling tabs and keeps back navigation', () {
    final restored = <String>[];
    final history = NavigationHistoryController(
      arabicHomeLabel: 'الرئيسية',
      englishHomeLabel: 'Home',
      restoreHome: () => restored.add('home'),
    );

    history.push(
      arabicLabel: 'المختبر',
      englishLabel: 'Lab',
      restore: () => restored.add('lab'),
      replaceFrom: 1,
    );
    history.push(
      arabicLabel: 'التبويب الأول',
      englishLabel: 'First tab',
      restore: () => restored.add('first'),
      replaceFrom: 2,
    );
    history.push(
      arabicLabel: 'التبويب الثاني',
      englishLabel: 'Second tab',
      restore: () => restored.add('second'),
      replaceFrom: 2,
    );

    expect(history.entries.map((entry) => entry.arabicLabel), [
      'الرئيسية',
      'المختبر',
      'التبويب الثاني',
    ]);
    expect(history.canGoBack, isTrue);

    history.stepBack();
    expect(history.entries.map((entry) => entry.arabicLabel), [
      'الرئيسية',
      'المختبر',
      'التبويب الأول',
    ]);
    expect(restored, ['first']);
  });
}
