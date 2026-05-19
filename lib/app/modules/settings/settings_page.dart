import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/settings_controller.dart';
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
        Obx(() => Wrap(
              spacing: 8,
              children: controller.supportedLocales.map((loc) {
                final isSelected =
                    controller.currentLocale == loc['code'];
                return ChoiceChip(
                  label: Text(loc['name']!),
                  selected: isSelected,
                  onSelected: (_) => controller.changeLocale(loc['code']!),
                );
              }).toList(),
            )),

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
      return Column(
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
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text('settings'.tr)),
      body: content,
    );
  }
}
