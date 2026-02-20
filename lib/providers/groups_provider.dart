import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/chat_group.dart';
import '../models/group_type.dart';
import '../models/message.dart';

final groupsProvider = StateNotifierProvider<GroupsNotifier, List<ChatGroup>>((ref) {
  return GroupsNotifier();
});

class GroupsNotifier extends StateNotifier<List<ChatGroup>> {
  GroupsNotifier() : super(_demoGroups);

  void addGroup(ChatGroup group) {
    state = [...state, group];
  }

  void updateGroup(String id, ChatGroup updatedGroup) {
    state = [
      for (final group in state)
        if (group.id == id) updatedGroup else group,
    ];
  }

  void deleteGroup(String id) {
    state = state.where((group) => group.id != id).toList();
  }

  void togglePin(String id) {
    state = [
      for (final group in state)
        if (group.id == id) group.copyWith(isPinned: !group.isPinned) else group,
    ];
  }

  void addMessage(String groupId, Message message) {
    state = [
      for (final group in state)
        if (group.id == groupId)
          group.copyWith(
            messages: [...group.messages, message],
            unreadCount: group.unreadCount + 1,
          )
        else
          group,
    ];
  }

  void markAsRead(String groupId) {
    state = [
      for (final group in state)
        if (group.id == groupId) group.copyWith(unreadCount: 0) else group,
    ];
  }

  String generateInviteLink(String groupId) {
    final uuid = const Uuid().v4().substring(0, 8);
    final link = 'https://mychat.app/join/$uuid';
    
    state = [
      for (final group in state)
        if (group.id == groupId) group.copyWith(inviteLink: link) else group,
    ];
    
    return link;
  }
}

// Demo data
final _demoGroups = [
  ChatGroup(
    id: '1',
    name: 'Tech Gadgets Store',
    description: 'Latest electronics and gadgets',
    type: GroupType.ecommerce,
    avatarUrl: '🛒',
    memberCount: 1234,
    createdAt: DateTime.now().subtract(const Duration(days: 30)),
    isPinned: true,
    unreadCount: 3,
    messages: [
      Message(
        id: 'm1',
        senderId: 'u1',
        senderName: 'Store Admin',
        senderAvatar: '👤',
        content: 'New iPhone 15 Pro available!',
        type: MessageType.product,
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
        metadata: {
          'productName': 'iPhone 15 Pro',
          'price': 999.99,
          'image': '📱',
          'rating': 4.8,
        },
      ),
      Message(
        id: 'm2',
        senderId: 'u2',
        senderName: 'John Doe',
        senderAvatar: '👨',
        content: 'Is it available in blue?',
        type: MessageType.text,
        timestamp: DateTime.now().subtract(const Duration(hours: 1)),
      ),
    ],
  ),
  ChatGroup(
    id: '2',
    name: 'Netflix & Chill',
    description: 'Movies and series recommendations',
    type: GroupType.movies,
    avatarUrl: '🎬',
    memberCount: 5678,
    createdAt: DateTime.now().subtract(const Duration(days: 60)),
    unreadCount: 12,
    messages: [
      Message(
        id: 'm3',
        senderId: 'u3',
        senderName: 'Movie Buff',
        senderAvatar: '🎭',
        content: 'Check out this new series!',
        type: MessageType.movie,
        timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
        metadata: {
          'title': 'The Last of Us',
          'genre': 'Drama, Sci-Fi',
          'rating': 9.2,
          'year': 2023,
          'image': '🎮',
        },
      ),
    ],
  ),
  ChatGroup(
    id: '3',
    name: 'Remote Jobs Hub',
    description: 'Find your dream remote job',
    type: GroupType.jobs,
    avatarUrl: '💼',
    memberCount: 3456,
    createdAt: DateTime.now().subtract(const Duration(days: 45)),
    unreadCount: 5,
    messages: [
      Message(
        id: 'm4',
        senderId: 'u4',
        senderName: 'HR Manager',
        senderAvatar: '👔',
        content: 'Senior Flutter Developer needed',
        type: MessageType.job,
        timestamp: DateTime.now().subtract(const Duration(hours: 5)),
        metadata: {
          'title': 'Senior Flutter Developer',
          'company': 'Tech Corp',
          'salary': '\$120k - \$150k',
          'location': 'Remote',
          'type': 'Full-time',
        },
      ),
    ],
  ),
  ChatGroup(
    id: '4',
    name: 'Viral Videos',
    description: 'Trending videos from around the world',
    type: GroupType.videos,
    avatarUrl: '🎥',
    memberCount: 8901,
    createdAt: DateTime.now().subtract(const Duration(days: 20)),
    unreadCount: 25,
    messages: [
      Message(
        id: 'm5',
        senderId: 'u5',
        senderName: 'Content Creator',
        senderAvatar: '📹',
        content: 'Amazing travel vlog!',
        type: MessageType.video,
        timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
        metadata: {
          'title': 'Exploring Japan 2024',
          'duration': '15:30',
          'views': '1.2M',
          'thumbnail': '🗾',
        },
      ),
    ],
  ),
  ChatGroup(
    id: '5',
    name: 'Live Concert Tonight',
    description: 'Join the live music event',
    type: GroupType.liveEvents,
    avatarUrl: '🔴',
    memberCount: 15234,
    createdAt: DateTime.now().subtract(const Duration(days: 5)),
    isPinned: true,
    unreadCount: 50,
    messages: [
      Message(
        id: 'm6',
        senderId: 'u6',
        senderName: 'Event Host',
        senderAvatar: '🎤',
        content: 'Live in 30 minutes!',
        type: MessageType.liveEvent,
        timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
        metadata: {
          'title': 'Rock Festival 2024',
          'viewers': 12500,
          'status': 'starting_soon',
        },
      ),
    ],
  ),
  ChatGroup(
    id: '6',
    name: 'General Chat',
    description: 'Random discussions',
    type: GroupType.general,
    avatarUrl: '💬',
    memberCount: 234,
    createdAt: DateTime.now().subtract(const Duration(days: 100)),
    unreadCount: 0,
    messages: [
      Message(
        id: 'm7',
        senderId: 'u7',
        senderName: 'Alice',
        senderAvatar: '👩',
        content: 'Hey everyone! How\'s it going?',
        type: MessageType.text,
        timestamp: DateTime.now().subtract(const Duration(hours: 12)),
      ),
    ],
  ),
];
