import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/app_model.dart';
import '../modules/app_detail/app_detail_page.dart';
import '../services/locale_service.dart';

class AppListTile extends StatelessWidget {
  final AppModel app;
  final int? rank;

  const AppListTile({super.key, required this.app, this.rank});

  @override
  Widget build(BuildContext context) {
    final locale = Get.find<LocaleService>().currentLocale.value;
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: InkWell(
        onTap: () => Get.to(() => AppDetailPage(uid: app.uid)),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              if (rank != null)
                SizedBox(
                  width: 32,
                  child: Text(
                    '$rank',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: rank! <= 3
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: CachedNetworkImage(
                  imageUrl: app.logo,
                  height: 48,
                  width: 48,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => Container(
                    height: 48,
                    width: 48,
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: Icon(Icons.apps, color: theme.colorScheme.primary),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(app.name(locale),
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(app.summary(locale),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (app.isRecommended)
                Icon(Icons.star, color: theme.colorScheme.primary, size: 20),
              const SizedBox(width: 4),
              Icon(Icons.chevron_right, color: theme.colorScheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
