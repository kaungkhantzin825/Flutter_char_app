import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/chat_group.dart';
import '../models/group_type.dart';
import '../providers/chat_provider.dart';
import '../widgets/chat_views/ecommerce_view.dart';
import '../widgets/chat_views/movies_view.dart';
import '../widgets/chat_views/jobs_view.dart';
import '../widgets/chat_views/videos_view.dart';
import '../widgets/chat_views/live_events_view.dart';
import '../widgets/chat_views/general_chat_view.dart';
import 'group_info_screen.dart';
import 'admin/admin_dashboard_screen.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final ChatGroup group;

  const ChatScreen({super.key, required this.group});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  @override
  void initState() {
    super.initState();
    _initializeChat();
  }

  Future<void> _initializeChat() async {
    final chatId = widget.group.id; // Already a string
    
    try {
      final chatIdInt = int.tryParse(chatId);
      if (chatIdInt == null) {
        debugPrint('Invalid chat ID: $chatId');
        return;
      }

      // Connect to Socket.IO and join chat room
      final socketService = ref.read(socketServiceProvider);
      await socketService.connect();
      socketService.joinChat(chatIdInt);

      // Mark messages as read
      ref.read(chatMessagesProvider(chatId).notifier).markAsRead();
    } catch (e) {
      // Handle error silently or show a snackbar
      debugPrint('Failed to initialize chat: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: _getGradientColors(widget.group.type.index),
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  widget.group.avatarUrl,
                  style: const TextStyle(fontSize: 20),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.group.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${widget.group.memberCount} members',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          // Admin button - only show for admins
          IconButton(
            icon: const Icon(Icons.admin_panel_settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AdminDashboardScreen(
                    chatId: int.parse(widget.group.id),
                    groupName: widget.group.name,
                    groupType: widget.group.type,
                  ),
                ),
              );
            },
            tooltip: 'Admin Dashboard',
          ),
          IconButton(
            icon: const Icon(Icons.videocam_outlined),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.call_outlined),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => GroupInfoScreen(group: widget.group),
                ),
              );
            },
          ),
        ],
      ),
      body: _buildChatView(widget.group.type),
    );
  }

  Widget _buildChatView(GroupType type) {
    switch (type) {
      case GroupType.ecommerce:
        return EcommerceView(group: widget.group);
      case GroupType.movies:
        return MoviesView(group: widget.group);
      case GroupType.jobs:
        return JobsView(group: widget.group);
      case GroupType.videos:
        return VideosView(group: widget.group);
      case GroupType.liveEvents:
        return LiveEventsView(group: widget.group);
      case GroupType.general:
        return GeneralChatView(group: widget.group);
    }
  }

  List<Color> _getGradientColors(int index) {
    final gradients = [
      [const Color(0xFF667EEA), const Color(0xFF764BA2)],
      [const Color(0xFFF093FB), const Color(0xFFF5576C)],
      [const Color(0xFF4FACFE), const Color(0xFF00F2FE)],
      [const Color(0xFF43E97B), const Color(0xFF38F9D7)],
      [const Color(0xFFFA709A), const Color(0xFFFEE140)],
      [const Color(0xFF30CFD0), const Color(0xFF330867)],
    ];
    return gradients[index % gradients.length];
  }
}
