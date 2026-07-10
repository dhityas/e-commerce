import 'dart:convert';

import 'package:apk_marketplace_tidiart/core/constants.dart';
import 'package:apk_marketplace_tidiart/core/database/app_database.dart';
import 'package:apk_marketplace_tidiart/features/settings/presentation/providers/development_mode_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SqliteDebugScreen extends ConsumerWidget {
  const SqliteDebugScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final toolsEnabled = ref.watch(developmentToolsEnabledProvider);
    if (!toolsEnabled) {
      return Scaffold(
        appBar: AppBar(title: const Text('SQLite Debug')),
        body: const Center(
          child: Text(
            'Development Mode nonaktif.\nAktifkan lewat Profile > Settings.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final debugDataAsync = ref.watch(sqliteDebugDataProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('SQLite Debug Viewer'),
        actions: [
          IconButton(
            onPressed: () => ref.invalidate(sqliteDebugDataProvider),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: debugDataAsync.when(
        data: (snapshot) => ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            _MetaTile(title: 'Database Path', value: snapshot.databasePath),
            const SizedBox(height: AppSpacing.sm),
            ...snapshot.tables.map((table) => _TableSection(table: table)),
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Text(
              'Gagal membaca database:\n$error',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}

class _MetaTile extends StatelessWidget {
  const _MetaTile({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 6),
          SelectableText(
            value,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _TableSection extends StatelessWidget {
  const _TableSection({required this.table});

  final SqliteDebugTable table;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        title: Text(table.name),
        subtitle: Text('${table.rowCount} rows'),
        children: [
          if (table.rows.isEmpty)
            const Padding(
              padding: EdgeInsets.only(bottom: AppSpacing.sm),
              child: Text('Tabel kosong'),
            )
          else
            ...table.rows.map((row) {
              final pretty = const JsonEncoder.withIndent('  ').convert(row);
              return Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(color: AppColors.borderSoft),
                ),
                child: SelectableText(
                  pretty,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class SqliteDebugSnapshot {
  const SqliteDebugSnapshot({required this.databasePath, required this.tables});

  final String databasePath;
  final List<SqliteDebugTable> tables;
}

class SqliteDebugTable {
  const SqliteDebugTable({
    required this.name,
    required this.rowCount,
    required this.rows,
  });

  final String name;
  final int rowCount;
  final List<Map<String, Object?>> rows;
}

final sqliteDebugDataProvider = FutureProvider<SqliteDebugSnapshot>((
  ref,
) async {
  final database = await ref.watch(appDatabaseProvider).database;
  final tableRows = await database.rawQuery(
    "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%' ORDER BY name",
  );

  final tables = <SqliteDebugTable>[];
  for (final tableRow in tableRows) {
    final tableName = tableRow['name'] as String;
    final countRows = await database.rawQuery(
      'SELECT COUNT(*) AS count FROM $tableName',
    );
    final total = (countRows.first['count'] as int?) ?? 0;
    final rows = await database.query(tableName, limit: 50);

    tables.add(SqliteDebugTable(name: tableName, rowCount: total, rows: rows));
  }

  return SqliteDebugSnapshot(databasePath: database.path, tables: tables);
});
