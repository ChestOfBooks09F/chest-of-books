import 'package:flutter_test/flutter_test.dart';
import 'package:chestofbooks/theme.dart';

void main() {
  test('uses the ChestOfBooks brand colors in Material 3 theme', () {
    final theme = buildTheme();
    expect(theme.useMaterial3, isTrue);
    expect(theme.scaffoldBackgroundColor, Brand.background);
    expect(theme.colorScheme.primary, Brand.accent);
    expect(theme.cardColor, Brand.paper);
    expect(theme.colorScheme.surface, Brand.paper);
  });
}
