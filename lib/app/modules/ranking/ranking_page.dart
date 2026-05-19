import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/home_controller.dart';
import '../../controllers/ranking_controller.dart';
import '../../widgets/app_list_tile.dart';
import '../../widgets/empty_state.dart';
import '../../utils/responsive.dart';

class RankingPage extends GetView<RankingController> {
  const RankingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);
    return isDesktop ? _DesktopRanking() : _MobileRanking();
  }
}

class _MobileRanking extends GetView<RankingController> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        // Search bar
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          child: const _RankingSearchBar(),
        ),
        // Rank type selector
        Padding(
          padding: const EdgeInsets.all(12),
          child: Obx(() => SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Material(
                  color: Colors.transparent,
                  child: Row(
                    children: RankingController.rankTypes.map((t) {
                      final isSelected = controller.currentType.value == t['value'];
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(t['label']!.tr),
                          selected: isSelected,
                          onSelected: (_) => controller.changeType(t['value']!),
                          selectedColor: theme.colorScheme.primaryContainer,
                        ),
                      );
                    }).toList(),
                  ),
                ),
              )),
        ),

        // List
        Expanded(
          child: Obx(() {
            if (controller.isLoading.value && controller.rankingItems.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (controller.hasError.value) {
              return EmptyState(
                message: 'error_loading'.tr,
                onRetry: () => controller.loadRanking(),
              );
            }
            if (controller.rankingItems.isEmpty) {
              return EmptyState(message: 'no_data'.tr);
            }
            return RefreshIndicator(
              onRefresh: () => controller.loadRanking(),
              child: ListView.builder(
                itemCount: controller.rankingItems.length + 1,
                itemBuilder: (_, i) {
                  if (i == controller.rankingItems.length) {
                    return controller.rankingItems.length <
                            controller.totalCount.value
                        ? Padding(
                            padding: const EdgeInsets.all(16),
                            child: Center(
                              child: TextButton(
                                onPressed: () => controller.loadMore(),
                                child: const Text('Load more'),
                              ),
                            ),
                          )
                        : const SizedBox.shrink();
                  }
                  final item = controller.rankingItems[i];
                  return AppListTile(
                    app: item.app,
                    rank: item.position,
                  );
                },
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _DesktopRanking extends GetView<RankingController> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ranking'.tr,
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          // Search bar
          const _RankingSearchBar(),
          const SizedBox(height: 12),
          Obx(() => SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Material(
                  color: Colors.transparent,
                  child: Row(
                    children: RankingController.rankTypes.map((t) {
                      final isSelected =
                          controller.currentType.value == t['value'];
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(t['label']!.tr),
                          selected: isSelected,
                          onSelected: (_) => controller.changeType(t['value']!),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              )),
          const SizedBox(height: 16),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value &&
                  controller.rankingItems.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              if (controller.rankingItems.isEmpty) {
                return EmptyState(message: 'no_data'.tr);
              }
              return ListView.builder(
                itemCount: controller.rankingItems.length,
                itemBuilder: (_, i) {
                  final item = controller.rankingItems[i];
                  return AppListTile(app: item.app, rank: item.position);
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _RankingSearchBar extends StatelessWidget {
  const _RankingSearchBar();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: Colors.transparent,
      child: TextField(
        decoration: InputDecoration(
          hintText: 'search'.tr,
          prefixIcon: const Icon(Icons.search),
          filled: true,
          fillColor: theme.colorScheme.surfaceContainerHighest,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(28),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
        ),
        readOnly: true,
        onTap: () {
          showSearch(
            context: context,
            delegate: _AppSearchDelegate(),
          );
        },
      ),
    );
  }
}

class _AppSearchDelegate extends SearchDelegate {
  @override
  String get searchFieldLabel => 'search'.tr;

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, null),
    );
  }

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () => query = '',
        ),
    ];
  }

  @override
  Widget buildResults(BuildContext context) => _buildResults(context);

  @override
  Widget buildSuggestions(BuildContext context) => _buildResults(context);

  Widget _buildResults(BuildContext context) {
    if (query.isEmpty) {
      return Center(
        child: Text('search'.tr,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                )),
      );
    }

    return FutureBuilder(
      future: Get.find<HomeController>().search(query),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final apps = snapshot.data ?? [];
        if (apps.isEmpty) {
          return Center(child: Text('no_data'.tr));
        }
        return ListView.builder(
          itemCount: apps.length,
          itemBuilder: (_, i) {
            final app = apps[i];
            return ListTile(
              leading: const Icon(Icons.apps),
              title: Text(app.name('en')),
              subtitle: Text(app.summary('en'), maxLines: 1),
              onTap: () {
                close(context, null);
                Get.toNamed('/app/${app.uid}');
              },
            );
          },
        );
      },
    );
  }
}
