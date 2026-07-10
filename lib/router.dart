import 'dart:convert';

import 'package:apk_marketplace_tidiart/features/auth/presentation/screens/login_screen.dart';
import 'package:apk_marketplace_tidiart/features/auth/presentation/screens/register_screen.dart';
import 'package:apk_marketplace_tidiart/features/cart/presentation/screens/cart_screen.dart';
import 'package:apk_marketplace_tidiart/features/chat/presentation/screens/chat_dummy_screen.dart';
import 'package:apk_marketplace_tidiart/features/checkout/presentation/screens/checkout_screen.dart';
import 'package:apk_marketplace_tidiart/features/debug/presentation/screens/sqlite_debug_screen.dart';
import 'package:apk_marketplace_tidiart/features/home/presentation/screens/home_screen.dart';
import 'package:apk_marketplace_tidiart/features/order/presentation/screens/orders_screen.dart';
import 'package:apk_marketplace_tidiart/features/order/presentation/screens/order_tracking_screen.dart';
import 'package:apk_marketplace_tidiart/features/payment/presentation/screens/payment_confirmation_screen.dart';
import 'package:apk_marketplace_tidiart/features/product/presentation/screens/product_detail_screen.dart';
import 'package:apk_marketplace_tidiart/features/settings/presentation/screens/profile_settings_screen.dart';
import 'package:apk_marketplace_tidiart/features/splash/presentation/screens/splash_screen.dart';
import 'package:apk_marketplace_tidiart/shared/widgets/error_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) {
          final tabParam = state.uri.queryParameters['tab'];
          final initialTabIndex = switch (tabParam) {
            'shop' => 1,
            'custom' => 1,
            'cart' => 2,
            'profile' => 3,
            _ => 0,
          };
          return HomeScreen(initialTabIndex: initialTabIndex);
        },
      ),
      GoRoute(
        path: '/product/:id',
        name: 'product-detail',
        builder: (context, state) {
          final productId = state.pathParameters['id'] ?? '';
          return ProductDetailScreen(productId: productId);
        },
      ),
      GoRoute(
        path: '/cart',
        name: 'cart',
        builder: (context, state) => const CartScreen(),
      ),
      GoRoute(
        path: '/checkout',
        name: 'checkout',
        builder: (context, state) {
          final extra = state.extra;
          List<String>? selectedProductIds;

          final selectedParam = state.uri.queryParameters['selected'];
          if (selectedParam != null && selectedParam.trim().isNotEmpty) {
            try {
              final decoded = jsonDecode(Uri.decodeComponent(selectedParam));
              if (decoded is List) {
                selectedProductIds = decoded
                    .map((id) => id.toString())
                    .where((id) => id.trim().isNotEmpty)
                    .toList(growable: false);
              }
            } catch (_) {
              selectedProductIds = null;
            }
          }

          if (extra is Map) {
            final rawIds = extra['selectedProductIds'];
            if (rawIds is List) {
              final extraIds = rawIds
                  .map((id) => id.toString())
                  .where((id) => id.trim().isNotEmpty)
                  .toList(growable: false);
              if (selectedProductIds?.isEmpty ?? true) {
                selectedProductIds = extraIds;
              }
            }
          }
          return CheckoutScreen(selectedProductIds: selectedProductIds);
        },
      ),
      GoRoute(
        path: '/payment-confirmation',
        name: 'payment-confirmation',
        builder: (context, state) {
          final extra = state.extra;
          String paymentMethod = 'BCA';
          double totalAmount = 0;
          String shippingAddress = '-';
          String shippingMethod = 'Regular';
          String shippingEta = '-';
          double shippingFee = 0;
          double packingFee = 0;
          double insuranceFee = 0;
          String orderNote = '';
          Map<String, String> itemNotes = const {};
          List<String>? selectedProductIds;

          if (extra is Map<String, dynamic>) {
            paymentMethod = extra['paymentMethod'] as String? ?? paymentMethod;
            totalAmount = (extra['totalAmount'] as num?)?.toDouble() ?? 0;
            shippingAddress =
                extra['shippingAddress'] as String? ?? shippingAddress;
            shippingMethod =
                extra['shippingMethod'] as String? ?? shippingMethod;
            shippingEta = extra['shippingEta'] as String? ?? shippingEta;
            shippingFee = (extra['shippingFee'] as num?)?.toDouble() ?? 0;
            packingFee = (extra['packingFee'] as num?)?.toDouble() ?? 0;
            insuranceFee = (extra['insuranceFee'] as num?)?.toDouble() ?? 0;
            orderNote = extra['orderNote'] as String? ?? '';
            final rawNotes = extra['itemNotes'];
            if (rawNotes is Map) {
              itemNotes = rawNotes.map(
                (key, value) => MapEntry(key.toString(), value.toString()),
              );
            }
            final rawSelectedIds = extra['selectedProductIds'];
            if (rawSelectedIds is List) {
              selectedProductIds = rawSelectedIds
                  .map((id) => id.toString())
                  .where((id) => id.trim().isNotEmpty)
                  .toList(growable: false);
            }
          }

          return PaymentConfirmationScreen(
            paymentMethod: paymentMethod,
            totalAmount: totalAmount,
            shippingAddress: shippingAddress,
            shippingMethod: shippingMethod,
            shippingEta: shippingEta,
            shippingFee: shippingFee,
            packingFee: packingFee,
            insuranceFee: insuranceFee,
            orderNote: orderNote,
            itemNotes: itemNotes,
            selectedProductIds: selectedProductIds,
          );
        },
      ),
      GoRoute(
        path: '/order-tracking',
        name: 'order-tracking',
        builder: (context, state) {
          final orderId = int.tryParse(
            state.uri.queryParameters['orderId'] ?? '',
          );
          return OrderTrackingScreen(orderId: orderId);
        },
      ),
      GoRoute(
        path: '/orders',
        name: 'orders',
        builder: (context, state) => const OrdersScreen(),
      ),
      GoRoute(
        path: '/chat-dummy',
        name: 'chat-dummy',
        builder: (context, state) {
          final title = state.extra is String ? state.extra as String : null;
          return ChatDummyScreen(productName: title);
        },
      ),
      GoRoute(
        path: '/profile-settings',
        name: 'profile-settings',
        builder: (context, state) => const ProfileSettingsScreen(),
      ),
      GoRoute(
        path: '/dev-sqlite-debug',
        name: 'dev-sqlite-debug',
        builder: (context, state) => const SqliteDebugScreen(),
      ),
    ],
    errorBuilder: (context, state) {
      return Scaffold(
        body: Center(
          child: AppErrorState(
            title: 'Halaman Tidak Ditemukan',
            message: 'Rute ${state.uri.path} tidak tersedia.',
            actionLabel: 'Kembali ke Home',
            onRetry: () => context.go('/home'),
          ),
        ),
      );
    },
  );
});
