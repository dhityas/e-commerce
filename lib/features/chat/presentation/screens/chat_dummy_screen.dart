import 'package:apk_marketplace_tidiart/core/constants.dart';
import 'package:flutter/material.dart';

class ChatDummyScreen extends StatefulWidget {
  const ChatDummyScreen({super.key, this.productName});

  final String? productName;

  @override
  State<ChatDummyScreen> createState() => _ChatDummyScreenState();
}

class _ChatDummyScreenState extends State<ChatDummyScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<_ChatMessage> _messages = <_ChatMessage>[
    const _ChatMessage(
      text:
          'Halo, kami dari TIDIART. Silakan tanya detail produk, stok, atau estimasi pengiriman.',
      isMe: false,
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      return;
    }

    setState(() {
      _messages.add(_ChatMessage(text: text, isMe: true));
      _messages.add(
        const _ChatMessage(
          text:
              'Terima kasih, pesan Anda sudah masuk. Tim admin akan membalas segera.',
          isMe: false,
        ),
      );
    });
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final productTitle = widget.productName;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          productTitle == null ? 'Chat Penjual' : 'Chat: $productTitle',
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: _messages.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final message = _messages[index];
                final align = message.isMe
                    ? Alignment.centerRight
                    : Alignment.centerLeft;
                final color = message.isMe
                    ? AppColors.mahoganyRed
                    : AppColors.warmWhite;
                final textColor = message.isMe
                    ? Colors.white
                    : AppColors.textPrimary;

                return Align(
                  alignment: align,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 280),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: message.isMe
                          ? null
                          : Border.all(color: AppColors.borderSoft),
                    ),
                    child: Text(
                      message.text,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: textColor),
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                0,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendMessage(),
                      decoration: const InputDecoration(
                        hintText: 'Tulis pesan...',
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  IconButton.filled(
                    onPressed: _sendMessage,
                    icon: const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatMessage {
  const _ChatMessage({required this.text, required this.isMe});

  final String text;
  final bool isMe;
}
