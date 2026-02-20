import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/chat_group.dart';
import '../../models/message.dart';
import '../../providers/chat_provider.dart';
import '../chat_input_widget.dart';

class MoviesView extends ConsumerWidget {
  final ChatGroup group;

  const MoviesView({super.key, required this.group});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final movies = group.messages.where((m) => m.type == MessageType.movie).toList();
    final messagesAsync = ref.watch(chatMessagesProvider(group.id));

    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Container(
            color: Colors.white,
            child: TabBar(
              labelColor: Color(0xFF6C5CE7),
              unselectedLabelColor: Colors.grey,
              indicatorColor: Color(0xFF6C5CE7),
              tabs: [
                Tab(icon: Icon(Icons.movie), text: 'Movies'),
                Tab(icon: Icon(Icons.chat), text: 'Chat'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                // Movies Tab
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _buildFeaturedMovie(),
                    const SizedBox(height: 24),
                    const Text(
                      'Recommended',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    ...movies.map((m) => _buildMovieCard(m)),
                    ..._buildDemoMovies(),
                  ],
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
          ChatInputWidget(chatId: group.id, hintText: 'Discuss movies...'),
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
              style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF6C5CE7), fontSize: 12),
            ),
            SizedBox(height: 4),
            Text(message.content),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturedMovie() {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        children: [
          Positioned(
            bottom: 16,
            left: 16,
            right: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '🎬 Featured',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Dune: Part Two',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Sci-Fi',
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.star, color: Colors.amber, size: 16),
                    const Text(
                      ' 8.9',
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            top: 16,
            right: 16,
            child: CircleAvatar(
              backgroundColor: Colors.white24,
              child: IconButton(
                icon: const Icon(Icons.play_arrow, color: Colors.white),
                onPressed: () {},
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMovieCard(Message message) {
    final metadata = message.metadata ?? {};
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 80,
              height: 120,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.purple[200]!, Colors.blue[200]!],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  metadata['image'] ?? '🎬',
                  style: const TextStyle(fontSize: 40),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    metadata['title'] ?? message.content,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    metadata['genre'] ?? 'Drama',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 16),
                      Text(' ${metadata['rating'] ?? '0.0'}'),
                      const SizedBox(width: 16),
                      Text(
                        '${metadata['year'] ?? '2024'}',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.play_circle_outline),
              color: const Color(0xFF6C5CE7),
              iconSize: 32,
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildDemoMovies() {
    final demos = [
      {'title': 'Oppenheimer', 'genre': 'Biography, Drama', 'rating': 8.5, 'year': 2023, 'icon': '💣'},
      {'title': 'Barbie', 'genre': 'Comedy, Adventure', 'rating': 7.2, 'year': 2023, 'icon': '💖'},
      {'title': 'The Batman', 'genre': 'Action, Crime', 'rating': 7.8, 'year': 2022, 'icon': '🦇'},
    ];

    return demos.map((movie) {
      return Card(
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 80,
                height: 120,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.orange[200]!, Colors.red[200]!],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    movie['icon'] as String,
                    style: const TextStyle(fontSize: 40),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      movie['title'] as String,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      movie['genre'] as String,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 16),
                        Text(' ${movie['rating']}'),
                        const SizedBox(width: 16),
                        Text(
                          '${movie['year']}',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.play_circle_outline),
                color: const Color(0xFF6C5CE7),
                iconSize: 32,
                onPressed: () {},
              ),
            ],
          ),
        ),
      );
    }).toList();
  }
}
