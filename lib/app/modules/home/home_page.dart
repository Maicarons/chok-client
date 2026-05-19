import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/home_controller.dart';
import '../../models/app_model.dart';
import '../../utils/responsive.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state.dart';

class HomePage extends GetView<HomeController> {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);
    return isDesktop ? _DesktopHome() : _MobileHome();
  }
}

class _MobileHome extends GetView<HomeController> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }
      if (controller.hasError.value) {
        return EmptyState(
          message: 'error_loading'.tr,
          onRetry: () => controller.refresh(),
        );
      }

      return RefreshIndicator(
        onRefresh: () => controller.refresh(),
        child: CustomScrollView(
          slivers: [
            // Search bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: _SearchBar(),
              ),
            ),

            // Hot Apps
            SliverToBoxAdapter(
              child: _SectionHeader(title: 'hot_apps'.tr),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.75,
                  crossAxisSpacing: 4,
                  mainAxisSpacing: 4,
                ),
                delegate: SliverChildBuilderDelegate(
                  (_, i) => AppCard(app: controller.hotApps[i]),
                  childCount: controller.hotApps.length,
                ),
              ),
            ),

            // Latest Apps
            SliverToBoxAdapter(
              child: _SectionHeader(title: 'latest_apps'.tr),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.75,
                  crossAxisSpacing: 4,
                  mainAxisSpacing: 4,
                ),
                delegate: SliverChildBuilderDelegate(
                  (_, i) => AppCard(app: controller.latestApps[i]),
                  childCount: controller.latestApps.length,
                ),
              ),
            ),

            // Collections
            if (controller.collections.isNotEmpty) ...[
              SliverToBoxAdapter(
                child: _SectionHeader(title: 'collections'.tr),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 140,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: controller.collections.length,
                    itemBuilder: (_, i) {
                      final col = controller.collections[i];
                      return Container(
                        width: 200,
                        margin: const EdgeInsets.only(right: 12),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.collections_bookmark,
                                    color: theme.colorScheme.primary, size: 28),
                                const Spacer(),
                                Text(col.name,
                                    style: theme.textTheme.titleSmall
                                        ?.copyWith(fontWeight: FontWeight.w600)),
                                Text(col.description,
                                    maxLines: 2,
                                    style: theme.textTheme.bodySmall),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],

            const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
          ],
        ),
      );
    });
  }
}

class _DesktopHome extends GetView<HomeController> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }
      if (controller.hasError.value) {
        return EmptyState(
          message: 'error_loading'.tr,
          onRetry: () => controller.refresh(),
        );
      }

      return RefreshIndicator(
        onRefresh: () => controller.refresh(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SearchBar(),
              const SizedBox(height: 24),

              // Hot Apps
              _SectionHeader(title: 'hot_apps'.tr),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: controller.hotApps
                    .map((app) => SizedBox(
                          width: 180,
                          height: 220,
                          child: AppCard(app: app),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 24),

              // Latest Apps
              _SectionHeader(title: 'latest_apps'.tr),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: controller.latestApps
                    .map((app) => SizedBox(
                          width: 180,
                          height: 220,
                          child: AppCard(app: app),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 24),

              // Collections
              if (controller.collections.isNotEmpty) ...[
                _SectionHeader(title: 'collections'.tr),
                const SizedBox(height: 12),
                SizedBox(
                  height: 120,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: controller.collections.length,
                    itemBuilder: (_, i) {
                      final col = controller.collections[i];
                      return Container(
                        width: 220,
                        margin: const EdgeInsets.only(right: 16),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.collections_bookmark,
                                    color: theme.colorScheme.primary),
                                const Spacer(),
                                Text(col.name,
                                    style: theme.textTheme.titleSmall
                                        ?.copyWith(fontWeight: FontWeight.w600)),
                                Text(col.description,
                                    maxLines: 1,
                                    style: theme.textTheme.bodySmall),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    });
  }
}

class _SearchBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: Colors.transparent,
      child: TextField(
        decoration: InputDecoration(
          hintText: 'search'.tr,
          prefixIcon: const Icon(Icons.search),
          suffixIcon: const Icon(Icons.keyboard_arrow_right),
          filled: true,
          fillColor: theme.colorScheme.surfaceContainerHighest,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(28),
            borderSide: BorderSide.none,
          ),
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

class _AppSearchDelegate extends SearchDelegate<AppModel?> {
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
  Widget buildResults(BuildContext context) => _buildSearchResults(context);

  @override
  Widget buildSuggestions(BuildContext context) => _buildSearchResults(context);

  Widget _buildSearchResults(BuildContext context) {
    if (query.isEmpty) {
      return Center(
        child: Text(
          'search'.tr,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      );
    }

    return FutureBuilder<List<AppModel>>(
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
                close(context, app);
                Get.toNamed('/app/${app.uid}');
              },
            );
          },
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        title,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
