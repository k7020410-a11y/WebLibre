import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weblibre/core/design/desktop_ui_system.dart';

void main() {
  group('DesktopUiTheme', () {
    test('derives chrome tokens from the active color scheme', () {
      final scheme = ColorScheme.fromSeed(seedColor: const Color(0xFF006A6A));

      final tokens = DesktopUiTheme.fromScheme(scheme);

      expect(tokens.radius, 18);
      expect(tokens.compactRadius, 12);
      expect(tokens.chrome, scheme.surfaceContainerLow);
      expect(tokens.selected, scheme.secondaryContainer);
    });

    test('copyWith and lerp preserve a complete shared token set', () {
      final first = DesktopUiTheme.fromScheme(ColorScheme.light());
      final changed = first.copyWith(radius: 24);
      final halfway = first.lerp(changed, .5);

      expect(changed.radius, 24);
      expect(halfway.radius, 21);
      expect(halfway.chrome, first.chrome);
      expect(first.lerp(null, .5), same(first));
    });
  });
}
