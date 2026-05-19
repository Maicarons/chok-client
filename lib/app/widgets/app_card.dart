import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/app_model.dart';
import '../modules/app_detail/app_detail_page.dart';
import '../services/locale_service.dart';

class AppCard extends StatelessWidget {
  final AppModel app;

  const AppCard({super.key, required this.app});

  @override
  Widget build(BuildContext context) {
    final locale = Get.find<LocaleService>().currentLocale.value;
    final theme = Theme.of(context);

    return Card(
      child: InkWell(
        onTap: () => Get.to(() => AppDetailPage(uid: app.uid)),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Logo
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: CachedNetworkImage(
                    imageUrl: app.logo,
                    height: 64,
                    width: 64,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(
                      height: 64,
                      width: 64,
                      color: theme.colorScheme.surfaceContainerHighest,
                      child: Icon(Icons.apps, color: theme.colorScheme.primary),
                    ),
                    errorWidget: (_, __, ___) => Container(
                      height: 64,
                      width: 64,
                      color: theme.colorScheme.surfaceContainerHighest,
                      child: Icon(Icons.apps, color: theme.colorScheme.primary),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              // Name
              Text(
                app.name(locale),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              // Summary
              Expanded(
                child: Text(
                  app.summary(locale),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              // Stats
              Row(
                children: [
                  Icon(Icons.visibility_outlined, size: 14,
                      color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(width: 4),
                  Text('${app.viewCount}',
                      style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant)),
                  const Spacer(),
                  if (app.isRecommended)
                    Icon(Icons.star, size: 14,
                        color: theme.colorScheme.primary),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
