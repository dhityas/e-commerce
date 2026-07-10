import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppNavigationMenuButton extends StatelessWidget {
  const AppNavigationMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: 'Navigasi',
      icon: const Icon(Icons.apps_outlined),
      onSelected: (value) {
        switch (value) {
          case 'home':
            context.go('/home');
            return;
          case 'shop':
            context.go('/home?tab=shop');
            return;
          case 'cart':
            context.go('/home?tab=cart');
            return;
          case 'profile':
            context.go('/home?tab=profile');
            return;
          case 'orders':
            context.go('/orders');
            return;
        }
      },
      itemBuilder: (context) => const [
        PopupMenuItem(value: 'home', child: Text('Home')),
        PopupMenuItem(value: 'shop', child: Text('Shop')),
        PopupMenuItem(value: 'cart', child: Text('Cart')),
        PopupMenuItem(value: 'profile', child: Text('Profile')),
        PopupMenuItem(value: 'orders', child: Text('Pesanan Saya')),
      ],
    );
  }
}
