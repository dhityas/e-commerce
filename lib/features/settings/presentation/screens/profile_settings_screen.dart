import 'package:apk_marketplace_tidiart/core/constants.dart';
import 'package:apk_marketplace_tidiart/features/settings/presentation/providers/development_mode_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ProfileSettingsScreen extends ConsumerWidget {
  const ProfileSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final devModeEnabled = ref.watch(developmentModeProvider);
    final toolsEnabled = ref.watch(developmentToolsEnabledProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text(
            'Mode Pengembangan',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          SwitchListTile(
            value: toolsEnabled,
            contentPadding: EdgeInsets.zero,
            title: const Text('Development Mode'),
            subtitle: Text(
              kDebugMode
                  ? 'Aktifkan untuk menampilkan tombol debug SQLite.'
                  : 'Hanya tersedia di debug build Flutter.',
            ),
            onChanged: kDebugMode
                ? (value) async {
                    await ref
                        .read(developmentModeProvider.notifier)
                        .setEnabled(value);
                  }
                : null,
          ),
          const SizedBox(height: AppSpacing.sm),
          if (devModeEnabled && kDebugMode)
            OutlinedButton.icon(
              onPressed: () => context.push('/dev-sqlite-debug'),
              icon: const Icon(Icons.storage_outlined),
              label: const Text('Buka SQLite Debug Viewer'),
            ),
        ],
      ),
    );
  }
}
