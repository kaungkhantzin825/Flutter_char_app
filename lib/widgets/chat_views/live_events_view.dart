import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/chat_group.dart';
import '../../models/message.dart';
import '../../providers/chat_provider.dart';
import '../chat_input_widget.dart';

class LiveEventsView extends ConsumerWidget {
  final ChatGroup group;

  const LiveEventsView({super.key, required this.group});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messagesAsync = ref.watch(chatMessagesProvider(group.id));

    return Column(
      children: [
        // Live Stream Area
        Expanded(
          child: messagesAsync.when(
            data: (messages) {
              final textMessages = messages.where((m) => m.type == MessageType.text).toList();
              return Stack(
                children: [
                  // Live Video Background
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.red[900]!,
                          Colors.purple[900]!,
                          Colors.blue[900]!,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('🎤', style: TextStyle(fontSize: 80)),
                          SizedBox(height: 16),
                          Text(
                            'LIVE',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Live Indicators
                  Positioned(
                    top: 16,
                    left: 16,
                    right: 16,
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.circle, color: Colors.white, size: 8),
                              SizedBox(width: 6),
                              Text('LIVE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.visibility, color: Colors.white, size: 14),
                              SizedBox(width: 4),
                              Text('12.5K', style: TextStyle(color: Colors.white, fontSize: 12)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Live Chat Messages
                  Positioned(
                    bottom: 16,
                    left: 0,
                    right: 0,
                    child: Container(
                      height: 200,
                      padding: const EdgeInsets.all(16),
                      child: ListView.builder(
                        reverse: true,
                        itemCount: textMessages.length,
                        itemBuilder: (context, index) {
                          final message = textMessages[textMessages.length - 1 - index];
                          return _buildLiveChatMessage(message);
                        },
                      ),
                    ),
                  ),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, __) => const Center(child: Text('Error loading messages')),
          ),
        ),
        // Chat Input
        ChatInputWidget(chatId: group.id, hintText: 'Send a message...'),
      ],
    );
  }

  Widget _buildLiveChatMessage(Message message) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(12),
      ),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(color: Colors.white),
          children: [
            TextSpan(
              text: '${message.senderName}: ',
              style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF6C5CE7)),
            ),
            TextSpan(text: message.content),
          ],
        ),
      ),
    );
  }
}
