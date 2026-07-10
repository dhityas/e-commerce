import 'package:apk_marketplace_tidiart/core/constants.dart';
import 'package:apk_marketplace_tidiart/features/auth/presentation/providers/auth_provider.dart';
import 'package:apk_marketplace_tidiart/features/cart/presentation/providers/cart_provider.dart';
import 'package:apk_marketplace_tidiart/features/cart/presentation/screens/cart_screen.dart';
import 'package:apk_marketplace_tidiart/features/home/presentation/screens/shop_screen.dart';
import 'package:apk_marketplace_tidiart/features/home/presentation/widgets/hero_banner_slider.dart';
import 'package:apk_marketplace_tidiart/features/home/presentation/widgets/product_card.dart';
import 'package:apk_marketplace_tidiart/features/product/presentation/providers/product_provider.dart';
import 'package:apk_marketplace_tidiart/features/settings/presentation/providers/development_mode_provider.dart';
import 'package:apk_marketplace_tidiart/shared/widgets/empty_state.dart';
import 'package:apk_marketplace_tidiart/shared/widgets/error_state.dart';
import 'package:apk_marketplace_tidiart/shared/widgets/loading_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key, this.initialTabIndex = 0});

  final int initialTabIndex;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialTabIndex.clamp(0, 3).toInt();
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextIndex = widget.initialTabIndex.clamp(0, 3).toInt();
    if (oldWidget.initialTabIndex == widget.initialTabIndex ||
        _selectedIndex == nextIndex) {
      return;
    }
    _selectedIndex = nextIndex;
  }

  @override
  Widget build(BuildContext context) {
    final debugToolsEnabled = ref.watch(developmentToolsEnabledProvider);
    final tabs = [
      const _HomeDashboardTab(),
      const ShopScreen(),
      const CartScreen(),
      const _ProfileTab(),
    ];

    return Scaffold(
      body: SafeArea(child: tabs[_selectedIndex]),
      floatingActionButton: debugToolsEnabled
          ? FloatingActionButton.small(
              tooltip: 'SQLite Debug',
              onPressed: () => context.push('/dev-sqlite-debug'),
              child: const Icon(Icons.storage_outlined),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            label: 'Shop',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_cart_outlined),
            label: 'Cart',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _HomeDashboardTab extends ConsumerStatefulWidget {
  const _HomeDashboardTab();

  @override
  ConsumerState<_HomeDashboardTab> createState() => _HomeDashboardTabState();
}

class _HomeDashboardTabState extends ConsumerState<_HomeDashboardTab> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsProvider);
    final cartCount = ref.watch(cartItemsCountProvider);
    final normalizedQuery = _searchQuery.trim().toLowerCase();

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.appName,
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(color: AppColors.mahoganyRed),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Premium Cultural Marketplace',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => context.go('/home?tab=cart'),
                  icon: Badge(
                    isLabelVisible: cartCount > 0,
                    label: Text('$cartCount'),
                    child: const Icon(Icons.shopping_bag_outlined),
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() => _searchQuery = value);
              },
              decoration: InputDecoration(
                hintText: 'Cari souvenir budaya, plakat, miniatur...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: normalizedQuery.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                        icon: const Icon(Icons.close),
                      ),
              ),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: HeroBannerSlider(),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Text(
              'Kategori Material',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 56,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              itemBuilder: (context, index) {
                return Chip(
                  label: Text(AppCategories.materials[index]),
                  avatar: const Icon(
                    Icons.circle,
                    size: 10,
                    color: AppColors.brassGold,
                  ),
                );
              },
              separatorBuilder: (context, index) =>
                  const SizedBox(width: AppSpacing.xs),
              itemCount: AppCategories.materials.length,
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: Text(
              'Produk Unggulan',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.lg,
          ),
          sliver: SliverToBoxAdapter(
            child: productsAsync.when(
              data: (products) {
                final filteredProducts = normalizedQuery.isEmpty
                    ? products.take(4).toList(growable: false)
                    : products
                          .where((product) {
                            final haystack = [
                              product.name,
                              product.subtitle,
                              product.material,
                              product.description,
                            ].join(' ').toLowerCase();
                            return haystack.contains(normalizedQuery);
                          })
                          .toList(growable: false);

                if (filteredProducts.isEmpty) {
                  return const AppEmptyState(
                    title: 'Produk Tidak Ditemukan',
                    message: 'Coba kata kunci lain untuk menemukan produk.',
                  );
                }
                return GridView.builder(
                  itemCount: filteredProducts.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: AppSpacing.md,
                    mainAxisSpacing: AppSpacing.md,
                    childAspectRatio: 0.62,
                  ),
                  itemBuilder: (context, index) {
                    final product = filteredProducts[index];
                    return ProductCard(
                      product: product,
                      onTap: () => context.push('/product/${product.id}'),
                    );
                  },
                );
              },
              loading: () => const ProductGridSkeleton(),
              error: (error, stackTrace) => AppErrorState(
                title: 'Gagal Memuat Produk',
                message: 'Periksa koneksi Anda lalu coba lagi.',
                onRetry: () => ref.invalidate(productsProvider),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ProfileTab extends ConsumerWidget {
  const _ProfileTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authSessionProvider);

    if (user == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: AppEmptyState(
            title: 'Profil Pengguna',
            message: 'Anda belum login. Silakan login untuk membuka profil.',
            actionLabel: 'Buka Login',
            onAction: () => context.push('/login'),
            icon: Icons.person_outline,
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          CircleAvatar(
            radius: 42,
            backgroundColor: AppColors.borderSoft,
            child: Text(
              user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: AppColors.mahoganyRed,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            user.name,
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            user.email,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.lg),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.history_outlined),
            title: const Text('Riwayat Pesanan'),
            subtitle: const Text('Lihat semua pesanan Anda'),
            onTap: () => context.push('/orders'),
          ),
          const Divider(),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.settings_outlined),
            title: const Text('Pengaturan Akun'),
            subtitle: const Text('Pengaturan akun dan mode pengembangan'),
            onTap: () => context.push('/profile-settings'),
          ),
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton.icon(
            onPressed: () async {
              await ref.read(authSessionProvider.notifier).logout();
              if (!context.mounted) {
                return;
              }
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Anda berhasil logout.')),
              );
            },
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}
