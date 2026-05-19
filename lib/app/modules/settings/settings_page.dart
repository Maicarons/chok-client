import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/settings_controller.dart';
import '../../theme/app_theme.dart';
import '../../utils/responsive.dart';

class SettingsPage extends GetView<SettingsController> {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);
    final theme = Theme.of(context);

    final content = ListView(
      padding: EdgeInsets.all(isDesktop ? 32 : 16),
      children: [
        // Language
        Text('language'.tr,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        Obx(() {
          final currentCode = controller.currentLocaleRx.value;
          return DropdownMenu<String>(
            initialSelection: currentCode,
            expandedInsets: EdgeInsets.zero,
            onSelected: (code) {
              if (code != null) controller.changeLocale(code);
            },
            dropdownMenuEntries: controller.supportedLocales
                .map((loc) => DropdownMenuEntry(
                      value: loc['code']!,
                      label: loc['name']!,
                    ))
                .toList(),
          );
        }),

        const SizedBox(height: 32),

        // Theme mode
        Text('theme'.tr,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        Obx(() {
          final currentMode = AppTheme.currentThemeMode;
          return SegmentedButton<ThemeMode>(
            selected: {currentMode},
            onSelectionChanged: (modes) =>
                controller.changeThemeMode(modes.first),
            segments: const [
              ButtonSegment(
                value: ThemeMode.system,
                icon: Icon(Icons.brightness_auto),
                label: Text('System'),
              ),
              ButtonSegment(
                value: ThemeMode.light,
                icon: Icon(Icons.light_mode),
                label: Text('Light'),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                icon: Icon(Icons.dark_mode),
                label: Text('Dark'),
              ),
            ],
          );
        }),

        const SizedBox(height: 24),

        // Accent color
        Text('accent_color'.tr,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        Obx(() {
          final currentAccent = AppTheme.currentAccentColor;
          return Wrap(
            spacing: 8,
            runSpacing: 8,
            children: AppTheme.accentColors.entries.map((entry) {
              final isSelected = currentAccent == entry.key;
              return GestureDetector(
                onTap: () => controller.changeAccentColor(entry.key),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: entry.value,
                    shape: BoxShape.circle,
                    border: isSelected
                        ? Border.all(
                            color: theme.colorScheme.onSurface, width: 3)
                        : null,
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: entry.value.withAlpha(100),
                              blurRadius: 8,
                              spreadRadius: 1,
                            )
                          ]
                        : null,
                  ),
                  child: isSelected
                      ? const Icon(Icons.check, color: Colors.white, size: 18)
                      : null,
                ),
              );
            }).toList(),
          );
        }),

        const SizedBox(height: 32),

        // Actions
        Text('actions'.tr,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        ListTile(
          leading: const Icon(Icons.sync),
          title: Text('data_sync'.tr),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => controller.syncData(),
        ),
        ListTile(
          leading: const Icon(Icons.delete_outline),
          title: Text('cache_clear'.tr),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => controller.clearCache(),
        ),

        const SizedBox(height: 32),

        // About
        Text('about'.tr,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('CHOKAPP',
                    style: theme.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('Version 1.0.0',
                    style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant)),
                const SizedBox(height: 4),
                Text('An open-source app discovery and sharing platform.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
        ),
      ],
    );

    if (isDesktop) {
      return Material(
        color: Colors.transparent,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(32, 24, 32, 0),
              child: Text('settings'.tr,
                  style: theme.textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700)),
            ),
            Expanded(child: content),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text('settings'.tr)),
      body: content,
    );
  }
}
