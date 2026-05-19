import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../controllers/app_detail_controller.dart';
import '../../services/locale_service.dart';
import '../../models/app_model.dart';
import '../../utils/responsive.dart';

class AppDetailPage extends StatefulWidget {
  final String uid;

  const AppDetailPage({super.key, required this.uid});

  @override
  State<AppDetailPage> createState() => _AppDetailPageState();
}

class _AppDetailPageState extends State<AppDetailPage> {
  late final AppDetailController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(AppDetailController(), tag: widget.uid);
    controller.loadApp(widget.uid);
  }

  @override
  void dispose() {
    Get.delete<AppDetailController>(tag: widget.uid);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);
    return Obx(() {
      if (controller.isLoading.value) {
        return Scaffold(
          appBar: AppBar(),
          body: const Center(child: CircularProgressIndicator()),
        );
      }
      if (controller.hasError.value || controller.app.value == null) {
        return Scaffold(
          appBar: AppBar(),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64),
                const SizedBox(height: 16),
                Text('error_loading'.tr),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => controller.loadApp(widget.uid),
                  child: Text('retry'.tr),
                ),
              ],
            ),
          ),
        );
      }

      final app = controller.app.value!;
      return isDesktop
          ? _DesktopDetailView(app: app, controller: controller)
          : _MobileDetailView(app: app, controller: controller);
    });
  }
}

class _MobileDetailView extends StatelessWidget {
  final AppModel app;
  final AppDetailController controller;

  const _MobileDetailView({required this.app, required this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Get.find<LocaleService>().currentLocale.value;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Header
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      theme.colorScheme.primaryContainer,
                      theme.colorScheme.secondaryContainer,
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 32, 16, 0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Hero(
                          tag: 'logo_${app.uid}',
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: CachedNetworkImage(
                              imageUrl: app.logo,
                              height: 80,
                              width: 80,
                              fit: BoxFit.cover,
                              errorWidget: (_, __, ___) => Container(
                                height: 80,
                                width: 80,
                                color: theme.colorScheme.primaryContainer,
                                child: Icon(Icons.apps,
                                    size: 40,
                                    color: theme.colorScheme.primary),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(app.name(locale),
                                  style: theme.textTheme.headlineSmall
                                      ?.copyWith(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text(app.summary(locale),
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.colorScheme.onSurface)),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: app.categories.map((cat) => Chip(
                                      label: Text(cat,
                                          style:
                                              const TextStyle(fontSize: 11)),
                                      materialTapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                      visualDensity: VisualDensity.compact,
                                    )).toList(),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Screenshots
          if (app.screenshots != null && app.screenshots!.isNotEmpty)
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                    child: Text('screenshots'.tr,
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600)),
                  ),
                  SizedBox(
                    height: 200,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemCount: app.screenshots!.length,
                      itemBuilder: (_, i) => GestureDetector(
                        onTap: () => _showScreenshot(context, app.screenshots![i]),
                        child: Container(
                          width: 280,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: theme.colorScheme.outlineVariant),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: CachedNetworkImage(
                              imageUrl: app.screenshots![i],
                              fit: BoxFit.cover,
                              placeholder: (_, __) => Container(
                                color: theme.colorScheme.surfaceContainerHighest,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Download buttons
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('download'.tr,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  ...app.platformNames.map((platform) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _DownloadButton(
                          platform: platform,
                          links: app.downloads[platform] ?? [],
                          onDownload: () =>
                              controller.recordDownload(platform),
                        ),
                      )),
                ],
              ),
            ),
          ),

          // Info cards
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('info'.tr,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (app.website != null)
                        _InfoCard(
                          icon: Icons.language,
                          label: 'website'.tr,
                          value: app.website!,
                          onTap: () => _launchUrl(app.website!),
                        ),
                      if (app.license != null)
                        _InfoCard(
                          icon: Icons.gavel,
                          label: 'license'.tr,
                          value: app.license!,
                        ),
                      _InfoCard(
                        icon: Icons.category,
                        label: 'categories'.tr,
                        value: app.categories.join(', '),
                      ),
                      if (app.tags != null && app.tags!.isNotEmpty)
                        _InfoCard(
                          icon: Icons.label,
                          label: 'tags'.tr,
                          value: app.tags!.join(', '),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Description (Markdown)
          if (app.descriptions != null && app.descriptions!.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('description'.tr,
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: MarkdownBody(
                          data: app.description(locale),
                          styleSheet: MarkdownStyleSheet(
                            h1: theme.textTheme.headlineSmall,
                            h2: theme.textTheme.titleLarge,
                            p: theme.textTheme.bodyMedium,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Report button
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('report_issue'.tr,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.flag_outlined),
                      label: Text('report_issue'.tr),
                      onPressed: () =>
                          _showReportDialog(context, controller),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SliverPadding(padding: EdgeInsets.only(bottom: 40)),
        ],
      ),
    );
  }
}

class _DesktopDetailView extends StatelessWidget {
  final AppModel app;
  final AppDetailController controller;

  const _DesktopDetailView({required this.app, required this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Get.find<LocaleService>().currentLocale.value;

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: CachedNetworkImage(
                        imageUrl: app.logo,
                        height: 100,
                        width: 100,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => Container(
                          height: 100, width: 100,
                          color: theme.colorScheme.primaryContainer,
                          child: Icon(Icons.apps, size: 48,
                              color: theme.colorScheme.primary),
                        ),
                      ),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(app.name(locale),
                              style: theme.textTheme.headlineLarge
                                  ?.copyWith(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Text(app.summary(locale),
                              style: theme.textTheme.bodyLarge
                                  ?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant)),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            children: app.categories.map((cat) =>
                                Chip(label: Text(cat))).toList(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                // Two-column layout
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left: Description + Screenshots
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Screenshots
                          if (app.screenshots != null && app.screenshots!.isNotEmpty) ...[
                            Text('screenshots'.tr,
                                style: theme.textTheme.titleLarge
                                    ?.copyWith(fontWeight: FontWeight.w600)),
                            const SizedBox(height: 12),
                            SizedBox(
                              height: 220,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: app.screenshots!.length,
                                itemBuilder: (_, i) => GestureDetector(
                                  onTap: () => _showScreenshot(
                                      context, app.screenshots![i]),
                                  child: Container(
                                    width: 340,
                                    margin: const EdgeInsets.only(right: 12),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                          color: theme.colorScheme.outlineVariant),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(16),
                                      child: CachedNetworkImage(
                                        imageUrl: app.screenshots![i],
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 32),
                          ],

                          // Markdown description
                          if (app.descriptions != null)
                            Card(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: MarkdownBody(
                                  data: app.description(locale),
                                  styleSheet: MarkdownStyleSheet(
                                    h1: theme.textTheme.headlineSmall,
                                    h2: theme.textTheme.titleLarge,
                                    p: theme.textTheme.bodyLarge,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 32),

                    // Right: Download + Info
                    Expanded(
                      flex: 2,
                      child: Column(
                        children: [
                          // Download section
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('download'.tr,
                                      style: theme.textTheme.titleLarge
                                          ?.copyWith(fontWeight: FontWeight.w600)),
                                  const SizedBox(height: 16),
                                  ...app.platformNames.map((platform) =>
                                      Padding(
                                        padding: const EdgeInsets.only(bottom: 8),
                                        child: _DownloadButton(
                                          platform: platform,
                                          links: app.downloads[platform] ?? [],
                                          onDownload: () =>
                                              controller.recordDownload(platform),
                                        ),
                                      )),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Info
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('info'.tr,
                                      style: theme.textTheme.titleLarge
                                          ?.copyWith(fontWeight: FontWeight.w600)),
                                  const SizedBox(height: 12),
                                  if (app.website != null)
                                    ListTile(
                                      leading: const Icon(Icons.language),
                                      title: Text(app.website!),
                                      onTap: () => _launchUrl(app.website!),
                                      dense: true,
                                    ),
                                  if (app.license != null)
                                    ListTile(
                                      leading: const Icon(Icons.gavel),
                                      title: Text(app.license!),
                                      dense: true,
                                    ),
                                  ListTile(
                                    leading: const Icon(Icons.category),
                                    title: Text(app.categories.join(', ')),
                                    dense: true,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Report
                          OutlinedButton.icon(
                            icon: const Icon(Icons.flag_outlined),
                            label: Text('report_issue'.tr),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                            ),
                            onPressed: () =>
                                _showReportDialog(context, controller),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DownloadButton extends StatelessWidget {
  final String platform;
  final List<String> links;
  final VoidCallback onDownload;

  const _DownloadButton({
    required this.platform,
    required this.links,
    required this.onDownload,
  });

  IconData _platformIcon() {
    switch (platform.toLowerCase()) {
      case 'android':
        return Icons.android;
      case 'ios':
        return Icons.phone_iphone;
      case 'windows':
        return Icons.desktop_windows;
      case 'macos':
        return Icons.laptop_mac;
      case 'linux':
        return Icons.computer;
      case 'web':
        return Icons.language;
      default:
        return Icons.download;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        onTap: () {
          onDownload();
          if (links.isNotEmpty) _launchUrl(links.first);
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Icon(_platformIcon(), color: theme.colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(platform,
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w500)),
              ),
              if (links.length > 1)
                PopupMenuButton<String>(
                  itemBuilder: (_) => links
                      .asMap()
                      .entries
                      .map((e) => PopupMenuItem(
                            value: e.value,
                            child: Text('Mirror ${e.key + 1}'),
                          ))
                      .toList(),
                  onSelected: _launchUrl,
                  child: const Icon(Icons.more_vert),
                ),
              const Icon(Icons.open_in_new, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  const _InfoCard({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 160,
      child: Card(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 20, color: theme.colorScheme.primary),
                const SizedBox(height: 4),
                Text(label,
                    style: theme.textTheme.labelSmall
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                const SizedBox(height: 2),
                Text(value,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

void _showScreenshot(BuildContext context, String url) {
  showDialog(
    context: context,
    builder: (_) => Dialog(
      backgroundColor: Colors.transparent,
      child: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: InteractiveViewer(
          child: CachedNetworkImage(imageUrl: url, fit: BoxFit.contain),
        ),
      ),
    ),
  );
}

void _showReportDialog(BuildContext context, AppDetailController controller) {
  final titleCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  final formKey = GlobalKey<FormState>();

  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: Text('report_issue'.tr),
      content: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: titleCtrl,
              decoration: InputDecoration(
                labelText: 'issue_title'.tr,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              validator: (v) => v?.isEmpty == true ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: descCtrl,
              decoration: InputDecoration(
                labelText: 'issue_description'.tr,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              maxLines: 3,
              validator: (v) => v?.isEmpty == true ? 'Required' : null,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('cancel'.tr),
        ),
        ElevatedButton(
          onPressed: () async {
            if (formKey.currentState?.validate() == true) {
              final ok = await controller.submitReport(
                titleCtrl.text,
                descCtrl.text,
              );
              if (context.mounted) {
                Navigator.pop(context);
                Get.snackbar(
                  ok ? 'Success' : 'Error',
                  ok ? 'Report submitted' : 'Failed to submit report',
                );
              }
            }
          },
          child: Text('submit'.tr),
        ),
      ],
    ),
  );
}

Future<void> _launchUrl(String url) async {
  final uri = Uri.tryParse(url);
  if (uri != null && await canLaunchUrl(uri)) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
