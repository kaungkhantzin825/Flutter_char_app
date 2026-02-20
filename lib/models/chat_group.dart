import 'group_type.dart';
import 'message.dart';

class ChatGroup {
  final String id;
  final String name;
  final String description;
  final GroupType type;
  final String avatarUrl;
  final List<Message> messages;
  final int memberCount;
  final DateTime createdAt;
  final String? inviteLink;
  final bool isPinned;
  final int unreadCount;

  ChatGroup({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    required this.avatarUrl,
    required this.messages,
    required this.memberCount,
    required this.createdAt,
    this.inviteLink,
    this.isPinned = false,
    this.unreadCount = 0,
  });

  ChatGroup copyWith({
    String? id,
    String? name,
    String? description,
    GroupType? type,
    String? avatarUrl,
    List<Message>? messages,
    int? memberCount,
    DateTime? createdAt,
    String? inviteLink,
    bool? isPinned,
    int? unreadCount,
  }) {
    return ChatGroup(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      type: type ?? this.type,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      messages: messages ?? this.messages,
      memberCount: memberCount ?? this.memberCount,
      createdAt: createdAt ?? this.createdAt,
      inviteLink: inviteLink ?? this.inviteLink,
      isPinned: isPinned ?? this.isPinned,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }

  Message? get lastMessage => messages.isNotEmpty ? messages.last : null;
}
