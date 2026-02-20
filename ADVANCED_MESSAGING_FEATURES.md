# Advanced Messaging Features Implementation Guide

## Overview
This guide covers implementing advanced messaging features:
- 📷 Photo/Image sharing
- 🎥 Video sharing  
- 🎤 Voice messages
- ✅ Message read receipts (seen status)
- 🗑️ Delete messages
- ↩️ Reply to messages
- ✏️ Edit messages

## Backend Changes

### 1. Database Schema Updates

Run this SQL to update your database:

```bash
cd backend_node
psql -U your_username -d your_database -f UPDATE_DATABASE_SCHEMA.sql
```

Or manually run:
```sql
ALTER TABLE messages 
ADD COLUMN IF NOT EXISTS reply_to_message_id INTEGER REFERENCES messages(id) ON DELETE SET NULL,
ADD COLUMN IF NOT EXISTS is_deleted BOOLEAN DEFAULT false,
ADD COLUMN IF NOT EXISTS deleted_at TIMESTAMP,
ADD COLUMN IF NOT EXISTS file_name VARCHAR(255),
ADD COLUMN IF NOT EXISTS file_size BIGINT,
ADD COLUMN IF NOT EXISTS duration INTEGER;

CREATE TABLE IF NOT EXISTS message_reads (
    message_id INTEGER REFERENCES messages(id) ON DELETE CASCADE,
    user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
    read_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (message_id, user_id)
);
```

### 2. Replace Messages Route

**File**: `backend_node/routes/messages.js`

Replace the current file with `messages_enhanced.js`:
```bash
cd backend_node/routes
mv messages.js messages_old.js
mv messages_enhanced.js messages.js
```

### 3. Update Upload Route

The new `upload.js` file has been created with support for:
- Images (JPEG, PNG, GIF, WebP)
- Videos (MP4, MOV, AVI, MKV, WebM)
- Audio (MP3, WAV, OGG, M4A, AAC)
- Documents (PDF, DOC, DOCX, TXT, XLS, XLSX, PPT, PPTX)

### 4. Update server.js

Make sure the upload route is included:
```javascript
const uploadRoutes = require('./routes/upload')();
app.use('/api/upload', uploadRoutes);
```

### 5. New Socket.IO Events

Add these events to `server.js`:

```javascript
// Message read event
socket.on('mark read', async (data) => {
  const { messageId, userId } = data;
  io.to(`chat_${data.chatId}`).emit('message read', {
    messageId,
    userId,
    readAt: new Date()
  });
});

// Message deleted event (already handled in route)
// Message edited event (already handled in route)
```

## Flutter Changes

### 1. Updated Message Model

✅ Already updated in `lib/models/message.dart` with:
- `isEdited`, `isDeleted` flags
- `mediaUrl`, `fileName`, `fileSize`, `duration`
- `replyToMessageId`, `replyMessageText`, `replyUserName`
- `readBy` list for read receipts
- New message types: `image`, `video`, `audio`, `voice`, `document`

### 2. Add Dependencies

Add to `pubspec.yaml`:
```yaml
dependencies:
  # Existing dependencies...
  
  # File picker and media
  image_picker: ^1.0.7
  file_picker: ^6.1.1
  video_player: ^2.8.2
  audioplayers: ^5.2.1
  cached_network_image: ^3.3.1
  
  # Recording
  record: ^5.0.4
  path_provider: ^2.1.2
  permission_handler: ^11.2.0
  
  # UI
  photo_view: ^0.14.0
  video_thumbnail: ^0.5.3
```

Run:
```bash
flutter pub get
```

### 3. Create Upload Service

Create `lib/services/upload_service.dart`:

```dart
import 'dart:io';
import 'package:dio/dio.dart';
import 'api_service.dart';

class UploadService {
  final _api = ApiService();

  Future<Map<String, dynamic>> uploadFile(
    File file, {
    required String type, // 'image', 'video', 'audio', 'document'
    Function(int, int)? onProgress,
  }) async {
    try {
      final fileName = file.path.split('/').last;
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(file.path, filename: fileName),
        'type': type,
      });

      final response = await _api.post(
        '/upload/single',
        data: formData,
        onSendProgress: onProgress,
      );

      return response.data['file'];
    } catch (e) {
      throw Exception('Failed to upload file: $e');
    }
  }

  Future<List<Map<String, dynamic>>> uploadMultipleFiles(
    List<File> files, {
    required String type,
    Function(int, int)? onProgress,
  }) async {
    try {
      final formData = FormData.fromMap({
        'files': files.map((file) async {
          final fileName = file.path.split('/').last;
          return await MultipartFile.fromFile(file.path, filename: fileName);
        }).toList(),
        'type': type,
      });

      final response = await _api.post(
        '/upload/multiple',
        data: formData,
        onSendProgress: onProgress,
      );

      return List<Map<String, dynamic>>.from(response.data['files']);
    } catch (e) {
      throw Exception('Failed to upload files: $e');
    }
  }
}
```

### 4. Update Message Service

Add to `lib/services/message_service.dart`:

```dart
// Mark single message as read
Future<void> markMessageAsRead(int messageId) async {
  try {
    await _api.post('/messages/$messageId/read');
  } catch (e) {
    throw Exception('Failed to mark as read: $e');
  }
}

// Get message read receipts
Future<List<dynamic>> getMessageReads(int messageId) async {
  try {
    final response = await _api.get('/messages/$messageId/reads');
    return response.data as List;
  } catch (e) {
    throw Exception('Failed to get reads: $e');
  }
}

// Send message with reply
Future<Map<String, dynamic>> sendMessageWithReply({
  required int chatId,
  required String message,
  String messageType = 'text',
  String? mediaUrl,
  Map<String, dynamic>? metadata,
  int? replyToMessageId,
  String? fileName,
  int? fileSize,
  int? duration,
}) async {
  try {
    final response = await _api.post(
      '/messages/$chatId',
      data: {
        'message': message,
        'messageType': messageType,
        if (mediaUrl != null) 'mediaUrl': mediaUrl,
        if (metadata != null) 'metadata': metadata,
        if (replyToMessageId != null) 'replyToMessageId': replyToMessageId,
        if (fileName != null) 'fileName': fileName,
        if (fileSize != null) 'fileSize': fileSize,
        if (duration != null) 'duration': duration,
      },
    );
    return response.data;
  } catch (e) {
    throw Exception('Failed to send message: $e');
  }
}
```

### 5. Update Socket Service

Add to `lib/services/socket_service.dart`:

```dart
// Listen for message read events
void onMessageRead(Function(dynamic) callback) {
  if (_socket != null) {
    _socket!.on('message read', callback);
  }
}

// Listen for message deleted events
void onMessageDeleted(Function(dynamic) callback) {
  if (_socket != null) {
    _socket!.on('message deleted', callback);
  }
}

// Listen for message edited events
void onMessageEdited(Function(dynamic) callback) {
  if (_socket != null) {
    _socket!.on('message edited', callback);
  }
}

// Mark message as read
void markMessageAsRead({
  required int chatId,
  required int messageId,
  required int userId,
}) {
  if (_socket != null && _isConnected) {
    _socket!.emit('mark read', {
      'chatId': chatId,
      'messageId': messageId,
      'userId': userId,
    });
  }
}
```

### 6. Enhanced Message Bubble Widget

Create `lib/widgets/message_bubble.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/message.dart';

class MessageBubble extends StatelessWidget {
  final Message message;
  final bool isMe;
  final VoidCallback? onReply;
  final VoidCallback? onDelete;
  final VoidCallback? onEdit;

  const MessageBubble({
    super.key,
    required this.message,
    required this.isMe,
    this.onReply,
    this.onDelete,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: () => _showOptions(context),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Row(
          mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isMe) ...[
              CircleAvatar(
                radius: 18,
                child: Text(message.senderAvatar),
              ),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Column(
                crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  if (!isMe)
                    Padding(
                      padding: const EdgeInsets.only(left: 8, bottom: 4),
                      child: Text(
                        message.senderName,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: isMe
                          ? const LinearGradient(
                              colors: [Color(0xFF6C5CE7), Color(0xFF764BA2)],
                            )
                          : null,
                      color: isMe ? null : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 5,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Reply preview
                        if (message.replyToMessageId != null)
                          _buildReplyPreview(),
                        
                        // Message content based on type
                        _buildMessageContent(),
                        
                        // Read receipts and timestamp
                        _buildMessageFooter(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (isMe) ...[
              const SizedBox(width: 8),
              CircleAvatar(
                radius: 18,
                backgroundColor: const Color(0xFF6C5CE7),
                child: const Text('👤', style: TextStyle(fontSize: 16)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildReplyPreview() {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border(
          left: BorderSide(
            color: isMe ? Colors.white : const Color(0xFF6C5CE7),
            width: 3,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            message.replyUserName ?? 'Unknown',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isMe ? Colors.white : const Color(0xFF6C5CE7),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            message.replyMessageText ?? '',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              color: isMe ? Colors.white70 : Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageContent() {
    if (message.isDeleted) {
      return Text(
        '🗑️ This message was deleted',
        style: TextStyle(
          color: isMe ? Colors.white70 : Colors.black54,
          fontStyle: FontStyle.italic,
        ),
      );
    }

    switch (message.type) {
      case MessageType.image:
        return _buildImageMessage();
      case MessageType.video:
        return _buildVideoMessage();
      case MessageType.audio:
      case MessageType.voice:
        return _buildAudioMessage();
      case MessageType.document:
        return _buildDocumentMessage();
      default:
        return Text(
          message.content,
          style: TextStyle(
            color: isMe ? Colors.white : Colors.black87,
            fontSize: 15,
          ),
        );
    }
  }

  Widget _buildImageMessage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (message.mediaUrl != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: CachedNetworkImage(
              imageUrl: message.mediaUrl!,
              width: 200,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                width: 200,
                height: 200,
                color: Colors.grey[300],
                child: const Center(child: CircularProgressIndicator()),
              ),
              errorWidget: (context, url, error) => const Icon(Icons.error),
            ),
          ),
        if (message.content.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              message.content,
              style: TextStyle(
                color: isMe ? Colors.white : Colors.black87,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildVideoMessage() {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 200,
              height: 150,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.play_circle_outline, size: 64, color: Colors.white),
            ),
          ],
        ),
        if (message.content.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              message.content,
              style: TextStyle(
                color: isMe ? Colors.white : Colors.black87,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildAudioMessage() {
    return Row(
      children: [
        Icon(
          message.type == MessageType.voice ? Icons.mic : Icons.audiotrack,
          color: isMe ? Colors.white : const Color(0xFF6C5CE7),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                message.fileName ?? 'Audio',
                style: TextStyle(
                  color: isMe ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (message.duration != null)
                Text(
                  _formatDuration(message.duration!),
                  style: TextStyle(
                    fontSize: 12,
                    color: isMe ? Colors.white70 : Colors.black54,
                  ),
                ),
            ],
          ),
        ),
        Icon(
          Icons.play_arrow,
          color: isMe ? Colors.white : const Color(0xFF6C5CE7),
        ),
      ],
    );
  }

  Widget _buildDocumentMessage() {
    return Row(
      children: [
        Icon(
          Icons.insert_drive_file,
          color: isMe ? Colors.white : const Color(0xFF6C5CE7),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                message.fileName ?? 'Document',
                style: TextStyle(
                  color: isMe ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (message.fileSize != null)
                Text(
                  _formatFileSize(message.fileSize!),
                  style: TextStyle(
                    fontSize: 12,
                    color: isMe ? Colors.white70 : Colors.black54,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMessageFooter() {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (message.isEdited)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Text(
                'edited',
                style: TextStyle(
                  fontSize: 10,
                  color: isMe ? Colors.white70 : Colors.black45,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          Text(
            _formatTime(message.timestamp),
            style: TextStyle(
              fontSize: 11,
              color: isMe ? Colors.white70 : Colors.grey[500],
            ),
          ),
          if (isMe && message.readBy != null && message.readBy!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Icon(
                Icons.done_all,
                size: 16,
                color: Colors.blue[300],
              ),
            ),
        ],
      ),
    );
  }

  void _showOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (onReply != null)
              ListTile(
                leading: const Icon(Icons.reply),
                title: const Text('Reply'),
                onTap: () {
                  Navigator.pop(context);
                  onReply!();
                },
              ),
            if (isMe && onEdit != null && !message.isDeleted)
              ListTile(
                leading: const Icon(Icons.edit),
                title: const Text('Edit'),
                onTap: () {
                  Navigator.pop(context);
                  onEdit!();
                },
              ),
            if (isMe && onDelete != null)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Delete', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  onDelete!();
                },
              ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
```

## Implementation Steps

### Backend
1. ✅ Run database migration SQL
2. ✅ Replace messages.js with enhanced version
3. ✅ Ensure upload.js is in routes folder
4. ✅ Restart backend server

### Flutter
1. ✅ Update Message model (already done)
2. ⏳ Add dependencies to pubspec.yaml
3. ⏳ Create UploadService
4. ⏳ Update MessageService with new methods
5. ⏳ Update SocketService with new events
6. ⏳ Create MessageBubble widget
7. ⏳ Update GeneralChatView to use MessageBubble
8. ⏳ Add media picker UI
9. ⏳ Test all features

## Testing Checklist

- [ ] Send text message
- [ ] Send image
- [ ] Send video
- [ ] Send voice message
- [ ] Reply to message
- [ ] Edit message
- [ ] Delete message
- [ ] See read receipts
- [ ] Real-time updates work

## Next Steps

This is a comprehensive feature set. Would you like me to:
1. Continue implementing the Flutter UI components?
2. Create the media picker interface?
3. Implement voice recording?
4. Add video player?

Let me know which part you'd like to focus on first!
