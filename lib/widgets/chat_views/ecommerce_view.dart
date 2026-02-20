import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/chat_group.dart';
import '../../models/message.dart';
import '../../providers/chat_provider.dart';
import '../chat_input_widget.dart';

class EcommerceView extends ConsumerWidget {
  final ChatGroup group;

  const EcommerceView({super.key, required this.group});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = group.messages.where((m) => m.type == MessageType.product).toList();
    final messagesAsync = ref.watch(chatMessagesProvider(group.id));

    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          // Tab Bar
          Container(
            color: Colors.white,
            child: TabBar(
              labelColor: Color(0xFF6C5CE7),
              unselectedLabelColor: Colors.grey,
              indicatorColor: Color(0xFF6C5CE7),
              tabs: [
                Tab(icon: Icon(Icons.shopping_bag), text: 'Products'),
                Tab(icon: Icon(Icons.chat), text: 'Chat'),
              ],
            ),
          ),
          // Tab Views
          Expanded(
            child: TabBarView(
              children: [
                // Products Tab
                products.isEmpty
                    ? const Center(child: Text('No products yet'))
                    : GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.75,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        itemCount: products.length + 3,
                        itemBuilder: (context, index) {
                          if (index < products.length) {
                            return _buildProductCard(products[index]);
                          }
                          return _buildDemoProductCard(index - products.length);
                        },
                      ),
                // Chat Tab
                messagesAsync.when(
                  data: (messages) {
                    final textMessages = messages.where((m) => m.type == MessageType.text).toList();
                    return textMessages.isEmpty
                        ? const Center(child: Text('No messages yet'))
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            reverse: true,
                            itemCount: textMessages.length,
                            itemBuilder: (context, index) {
                              final message = textMessages[textMessages.length - 1 - index];
                              return _buildMessageBubble(message);
                            },
                          );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (_, __) => const Center(child: Text('Error loading messages')),
                ),
              ],
            ),
          ),
          // Chat Input
          ChatInputWidget(
            chatId: group.id,
            hintText: 'Ask about products...',
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(Message message) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.senderName,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF6C5CE7),
                fontSize: 12,
              ),
            ),
            SizedBox(height: 4),
            Text(message.content),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(Message message) {
    final metadata = message.metadata ?? {};
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue[100]!, Colors.purple[100]!],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Center(
                child: Text(
                  metadata['image'] ?? '📦',
                  style: const TextStyle(fontSize: 48),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  metadata['productName'] ?? message.content,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      '\$${metadata['price'] ?? '0.00'}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF6C5CE7),
                      ),
                    ),
                    const Spacer(),
                    const Icon(Icons.star, size: 14, color: Colors.amber),
                    Text(
                      ' ${metadata['rating'] ?? '0.0'}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDemoProductCard(int index) {
    final demoProducts = [
      {'name': 'MacBook Pro M3', 'price': 1999.99, 'icon': '💻', 'rating': 4.9},
      {'name': 'AirPods Pro', 'price': 249.99, 'icon': '🎧', 'rating': 4.7},
      {'name': 'Apple Watch', 'price': 399.99, 'icon': '⌚', 'rating': 4.8},
    ];

    final product = demoProducts[index % demoProducts.length];

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.orange[100]!, Colors.pink[100]!],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Center(
                child: Text(
                  product['icon'] as String,
                  style: const TextStyle(fontSize: 48),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product['name'] as String,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      '\$${product['price']}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF6C5CE7),
                      ),
                    ),
                    const Spacer(),
                    const Icon(Icons.star, size: 14, color: Colors.amber),
                    Text(
                      ' ${product['rating']}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
