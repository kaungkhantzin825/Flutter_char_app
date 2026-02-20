enum MessageType {
  text,
  image,
  video,
  audio,
  voice,
  document,
  product,
  movie,
  job,
  liveEvent,
}

class Message {
  final String id;
  final String senderId;
  final String senderName;
  final String senderAvatar;
  final String content;
  final MessageType type;
  final DateTime timestamp;
  final Map<String, dynamic>? metadata;
  final bool isEdited;
  final bool isDeleted;
  final String? mediaUrl;
  final String? fileName;
  final int? fileSize;
  final int? duration; // For voice/video in seconds
  final String? replyToMessageId;
  final String? replyMessageText;
  final String? replyUserName;
  final List<MessageRead>? readBy;

  Message({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.senderAvatar,
    required this.content,
    required this.type,
    required this.timestamp,
    this.metadata,
    this.isEdited = false,
    this.isDeleted = false,
    this.mediaUrl,
    this.fileName,
    this.fileSize,
    this.duration,
    this.replyToMessageId,
    this.replyMessageText,
    this.replyUserName,
    this.readBy,
  });

  Message copyWith({
    String? content,
    bool? isEdited,
    bool? isDeleted,
    List<MessageRead>? readBy,
  }) {
    return Message(
      id: id,
      senderId: senderId,
      senderName: senderName,
      senderAvatar: senderAvatar,
      content: content ?? this.content,
      type: type,
      timestamp: timestamp,
      metadata: metadata,
      isEdited: isEdited ?? this.isEdited,
      isDeleted: isDeleted ?? this.isDeleted,
      mediaUrl: mediaUrl,
      fileName: fileName,
      fileSize: fileSize,
      duration: duration,
      replyToMessageId: replyToMessageId,
      replyMessageText: replyMessageText,
      replyUserName: replyUserName,
      readBy: readBy ?? this.readBy,
    );
  }
}

class MessageRead {
  final String userId;
  final DateTime readAt;

  MessageRead({
    required this.userId,
    required this.readAt,
  });

  factory MessageRead.fromJson(Map<String, dynamic> json) {
    return MessageRead(
      userId: json['user_id'].toString(),
      readAt: DateTime.parse(json['read_at']),
    );
  }
}
