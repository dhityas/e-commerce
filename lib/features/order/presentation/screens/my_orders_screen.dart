import 'package:apk_marketplace_tidiart/core/constants.dart';
import 'package:apk_marketplace_tidiart/features/order/presentation/providers/order_provider.dart';
import 'package:apk_marketplace_tidiart/features/order/presentation/widgets/order_card_widget.dart';
import 'package:apk_marketplace_tidiart/features/order/presentation/widgets/order_tabs_widget.dart';
import 'package:apk_marketplace_tidiart/shared/widgets/empty_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class MyOrdersScreen extends ConsumerStatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  ConsumerState<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends ConsumerState<MyOrdersScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _showSearchField = false;

  @override
  void initState() {
    super.initState();
    ref.read(orderSearchProvider.notifier).state = '';
    ref.read(orderFilterProvider.notifier).setFilter(OrderFilterTab.all);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleSearchField() {
    setState(() => _showSearchField = !_showSearchField);
    if (_showSearchField) {
      return;
    }
    _searchController.clear();
    ref.read(orderSearchProvider.notifier).state = '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          tooltip: 'Kembali',
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
              return;
            }
            context.go('/home');
          },
        ),
        title: const Text('Pesanan Saya'),
        actions: [
          IconButton(
            onPressed: _toggleSearchField,
            tooltip: _showSearchField ? 'Tutup Pencarian' : 'Cari Pesanan',
            icon: Icon(_showSearchField ? Icons.close : Icons.search),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                0,
              ),
              child: OrderTabsWidget(),
            ),
            if (_showSearchField)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  0,
                ),
                child: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _searchController,
                  builder: (context, value, _) {
                    return TextField(
                      controller: _searchController,
                      textInputAction: TextInputAction.search,
                      onChanged: (text) {
                        ref.read(orderSearchProvider.notifier).state = text;
                      },
                      decoration: InputDecoration(
                        hintText: 'Cari nama produk atau ID pesanan',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: value.text.trim().isEmpty
                            ? null
                            : IconButton(
                                onPressed: () {
                                  _searchController.clear();
                                  ref.read(orderSearchProvider.notifier).state =
                                      '';
                                },
                                icon: const Icon(Icons.close),
                              ),
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: AppSpacing.sm),
            const Expanded(child: _OrderListSection()),
          ],
        ),
      ),
    );
  }
}

class _OrderListSection extends ConsumerWidget {
  const _OrderListSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(filteredMyOrdersProvider);
    final activeFilter = ref.watch(
      orderFilterProvider.select((value) => value),
    );
    final searchQuery = ref.watch(orderSearchProvider.select((value) => value));

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(myOrdersListProvider);
        ref.invalidate(filteredMyOrdersProvider);
        await ref.read(myOrdersListProvider.future);
      },
      child: ordersAsync.when(
        data: (orders) {
          if (orders.isEmpty) {
            final hasSearch = searchQuery.trim().isNotEmpty;
            final hasFilter = activeFilter != OrderFilterTab.all;
            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                ),
                child: AppEmptyState(
                  title: 'Pesanan Tidak Ditemukan',
                  message: hasSearch || hasFilter
                      ? 'Ubah kata kunci pencarian atau tab status pesanan.'
                      : 'Belum ada pesanan yang tercatat untuk akun Anda.',
                  icon: Icons.receipt_long_outlined,
                ),
              ),
            );
          }

          return ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              AppSpacing.lg,
            ),
            itemCount: orders.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) {
              final order = orders[index];
              return OrderCardWidget(
                order: order,
                onContactSeller: () {
                  context.push('/chat-dummy', extra: order.storeName);
                },
                onConfirmReceived:
                    activeFilter == OrderFilterTab.shipped &&
                        order.canConfirmReceived
                    ? () async {
                        try {
                          final success = await ref.read(
                            confirmOrderReceivedProvider(
                              order.localOrderId,
                            ).future,
                          );
                          if (!context.mounted) {
                            return;
                          }
                          if (success) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Pesanan berhasil dikonfirmasi diterima.',
                                ),
                              ),
                            );
                            ref.invalidate(myOrdersListProvider);
                            ref.invalidate(filteredMyOrdersProvider);
                            return;
                          }
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Konfirmasi belum bisa. Tunggu 2-4 hari setelah status Dikirim.',
                              ),
                            ),
                          );
                        } catch (_) {
                          if (!context.mounted) {
                            return;
                          }
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Gagal konfirmasi pesanan. Coba lagi.',
                              ),
                            ),
                          );
                        }
                      }
                    : null,
              );
            },
          );
        },
        loading: () => ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 120),
            Center(child: CircularProgressIndicator()),
          ],
        ),
        error: (error, stackTrace) => ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
              ),
              child: AppEmptyState(
                title: 'Gagal Memuat Pesanan',
                message: error.toString(),
                icon: Icons.error_outline,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
