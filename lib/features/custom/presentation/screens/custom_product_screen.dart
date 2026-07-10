import 'package:apk_marketplace_tidiart/core/constants.dart';
import 'package:apk_marketplace_tidiart/shared/widgets/luxury_card.dart';
import 'package:flutter/material.dart';

class CustomProductScreen extends StatefulWidget {
  const CustomProductScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<CustomProductScreen> createState() => _CustomProductScreenState();
}

class _CustomProductScreenState extends State<CustomProductScreen> {
  final TextEditingController _textController = TextEditingController();
  String _selectedFont = 'Playfair Display';
  final List<String> _fontOptions = [
    'Playfair Display',
    'Cormorant Garamond',
    'Inter',
  ];

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final content = SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Custom Product Tool',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          LuxuryCard(
            child: SizedBox(
              height: 180,
              width: double.infinity,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.image_outlined,
                    size: 32,
                    color: AppColors.brassGold,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Plaque Preview Area',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _textController,
            decoration: const InputDecoration(
              labelText: 'Teks Plakat',
              hintText: 'Contoh: Apresiasi Mitra Strategis 2026',
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          DropdownButtonFormField<String>(
            initialValue: _selectedFont,
            decoration: const InputDecoration(labelText: 'Font Selector'),
            items: _fontOptions
                .map((font) => DropdownMenuItem(value: font, child: Text(font)))
                .toList(growable: false),
            onChanged: (value) {
              if (value == null) {
                return;
              }
              setState(() => _selectedFont = value);
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Upload logo masih placeholder UI.'),
                ),
              );
            },
            icon: const Icon(Icons.upload_file_outlined),
            label: const Text('Upload Logo Placeholder'),
          ),
        ],
      ),
    );

    if (widget.embedded) {
      return content;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Custom Product')),
      body: content,
    );
  }
}
