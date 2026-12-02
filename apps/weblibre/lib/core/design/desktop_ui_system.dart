/*
 * Copyright (c) 2024-2026 Fabian Freund.
 *
 * This file is part of WebLibre (see https://weblibre.eu).
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU Affero General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 */
import 'package:flutter/material.dart';
import 'package:flutter_mozilla_components/flutter_mozilla_components.dart'
    show BookmarkRoot;
import 'package:go_router/go_router.dart';
import 'package:weblibre/core/routing/routes.dart';
import 'package:weblibre/features/geckoview/features/bookmarks/domain/repositories/bookmarks.dart';
import 'package:weblibre/l10n/generated/app_localizations.dart';

/// Shared Fluent/Plasma-inspired browser chrome tokens. Tokens are derived from
/// the active Material color scheme, so existing themes and OLED mode remain
/// authoritative instead of introducing a second, disconnected palette.
@immutable
class DesktopUiTheme extends ThemeExtension<DesktopUiTheme> {
  const DesktopUiTheme({
    required this.chrome,
    required this.panel,
    required this.panelRaised,
    required this.outline,
    required this.hover,
    required this.selected,
    required this.radius,
    required this.compactRadius,
  });

  final Color chrome;
  final Color panel;
  final Color panelRaised;
  final Color outline;
  final Color hover;
  final Color selected;
  final double radius;
  final double compactRadius;

  factory DesktopUiTheme.fromScheme(ColorScheme scheme) => DesktopUiTheme(
    chrome: scheme.surfaceContainerLow,
    panel: scheme.surfaceContainer,
    panelRaised: scheme.surfaceContainerHigh,
    outline: scheme.outlineVariant.withValues(alpha: .55),
    hover: scheme.onSurface.withValues(alpha: .07),
    selected: scheme.secondaryContainer,
    radius: 18,
    compactRadius: 12,
  );

  static DesktopUiTheme of(BuildContext context) =>
      Theme.of(context).extension<DesktopUiTheme>() ??
      DesktopUiTheme.fromScheme(Theme.of(context).colorScheme);

  @override
  DesktopUiTheme copyWith({
    Color? chrome,
    Color? panel,
    Color? panelRaised,
    Color? outline,
    Color? hover,
    Color? selected,
    double? radius,
    double? compactRadius,
  }) => DesktopUiTheme(
    chrome: chrome ?? this.chrome,
    panel: panel ?? this.panel,
    panelRaised: panelRaised ?? this.panelRaised,
    outline: outline ?? this.outline,
    hover: hover ?? this.hover,
    selected: selected ?? this.selected,
    radius: radius ?? this.radius,
    compactRadius: compactRadius ?? this.compactRadius,
  );

  @override
  DesktopUiTheme lerp(covariant DesktopUiTheme? other, double t) {
    if (other == null) return this;
    return DesktopUiTheme(
      chrome: Color.lerp(chrome, other.chrome, t)!,
      panel: Color.lerp(panel, other.panel, t)!,
      panelRaised: Color.lerp(panelRaised, other.panelRaised, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
      hover: Color.lerp(hover, other.hover, t)!,
      selected: Color.lerp(selected, other.selected, t)!,
      radius: radius + (other.radius - radius) * t,
      compactRadius: compactRadius + (other.compactRadius - compactRadius) * t,
    );
  }
}

/// A reusable elevated surface for browser pages and dialogs.
class DesktopSurface extends StatelessWidget {
  const DesktopSurface({
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.radius,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final tokens = DesktopUiTheme.of(context);
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: tokens.panel,
        borderRadius: BorderRadius.circular(radius ?? tokens.radius),
        border: Border.all(color: tokens.outline),
      ),
      child: child,
    );
  }
}

/// Desktop navigation rail shared by the browser shell. Its narrow mode is
/// designed for phone-sized Android screens; expansion overlays the page rather
/// than rebuilding or reparenting the native GeckoView surface.
class DesktopNavigationSidebar extends StatefulWidget {
  const DesktopNavigationSidebar({super.key});

  @override
  State<DesktopNavigationSidebar> createState() =>
      _DesktopNavigationSidebarState();
}

class _DesktopNavigationSidebarState extends State<DesktopNavigationSidebar> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    final tokens = DesktopUiTheme.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final isArabic = language == 'ar';
    String label(String arabic, String english, String Function(AppLocalizations) translate) =>
        isArabic ? arabic : (l10n == null ? english : translate(l10n));
    final entries = <_DesktopNavigationEntry>[
      _DesktopNavigationEntry(
        icon: Icons.bookmarks_outlined,
        label: label(
          'الإشارات المرجعية',
          'Bookmarks',
          (l10n) => l10n.browserActions_showBookmarksTitle,
        ),
        open: () => BookmarkListRoute(
          entryGuid: BookmarkRoot.root.id,
        ).push<void>(context),
      ),
      _DesktopNavigationEntry(
        icon: Icons.history,
        label: label('السجل', 'History', (l10n) => l10n.browserActions_showHistoryTitle),
        open: () => const HistoryRoute().push<void>(context),
      ),
      _DesktopNavigationEntry(
        icon: Icons.download_outlined,
        label: label('التنزيلات', 'Downloads', (l10n) => l10n.browserActions_showDownloadsTitle),
        open: () => const HistoryDownloadsRoute().push<void>(context),
      ),
      _DesktopNavigationEntry(
        icon: Icons.tab_outlined,
        label: label(
          'إدارة علامات التبويب',
          'Tabs',
          (l10n) => l10n.browserActions_showTabViewTitle,
        ),
        open: () => const TabViewRoute().push<void>(context),
      ),
      _DesktopNavigationEntry(
        icon: Icons.extension_outlined,
        label: label('الإضافات', 'Extensions', (l10n) => l10n.addons_managerTitle),
        open: () => const AddonManagerRoute().push<void>(context),
      ),
      _DesktopNavigationEntry(
        icon: Icons.person_outline,
        label: label('الملفات الشخصية', 'Profiles', (l10n) => l10n.browserActions_showProfilesTitle),
        open: () => ProfileListRoute().push<void>(context),
      ),
      _DesktopNavigationEntry(
        icon: Icons.settings_outlined,
        label: label('الإعدادات', 'Settings', (l10n) => l10n.browserActions_openSettingsTitle),
        open: () => SettingsRoute().push<void>(context),
      ),
    ];

    return Material(
      color: tokens.chrome.withValues(alpha: .97),
      elevation: _expanded ? 8 : 2,
      borderRadius: BorderRadiusDirectional.only(
        topStart: Radius.circular(tokens.compactRadius),
        bottomStart: Radius.circular(tokens.compactRadius),
      ),
      clipBehavior: Clip.antiAlias,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        width: _expanded ? 228 : 52,
        decoration: BoxDecoration(
          border: BorderDirectional(end: BorderSide(color: tokens.outline)),
        ),
        child: Column(
          children: [
            _SidebarToggle(
              expanded: _expanded,
              onPressed: () => setState(() => _expanded = !_expanded),
            ),
            Divider(height: 1, color: tokens.outline),
            const SizedBox(height: 6),
            for (final entry in entries)
              _SidebarEntryButton(
                entry: entry,
                expanded: _expanded,
                onActivate: () {
                  setState(() => _expanded = false);
                  entry.open();
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _DesktopNavigationEntry {
  const _DesktopNavigationEntry({
    required this.icon,
    required this.label,
    required this.open,
  });
  final IconData icon;
  final String label;
  final VoidCallback open;
}

class _SidebarToggle extends StatelessWidget {
  const _SidebarToggle({required this.expanded, required this.onPressed});
  final bool expanded;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: expanded ? 'Collapse sidebar' : 'Expand sidebar',
    onPressed: onPressed,
    icon: Icon(expanded ? Icons.menu_open : Icons.menu),
  );
}

class _SidebarEntryButton extends StatelessWidget {
  const _SidebarEntryButton({
    required this.entry,
    required this.expanded,
    required this.onActivate,
  });
  final _DesktopNavigationEntry entry;
  final bool expanded;
  final VoidCallback onActivate;

  Future<void> _showContextMenu(
    BuildContext context,
    TapDownDetails details,
  ) async {
    final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
    final position = RelativeRect.fromRect(
      Rect.fromPoints(
        details.globalPosition,
        details.globalPosition,
      ),
      Offset.zero & overlay.size,
    );
    await showMenu<void>(
      context: context,
      position: position,
      items: [PopupMenuItem<void>(onTap: onActivate, child: Text(entry.label))],
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = DesktopUiTheme.of(context);
    final content = Container(
      height: 44,
      margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(tokens.compactRadius),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(tokens.compactRadius),
          onTap: onActivate,
          onLongPress: onActivate,
          child: Row(
            mainAxisAlignment: expanded
                ? MainAxisAlignment.start
                : MainAxisAlignment.center,
            children: [
              const SizedBox(width: 12),
              Icon(entry.icon, size: 21),
              if (expanded) ...[
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    entry.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
      ),
    );
    return Tooltip(
      message: entry.label,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onSecondaryTapDown: (details) => _showContextMenu(context, details),
          child: content,
        ),
      ),
    );
  }
}
