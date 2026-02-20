import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../models/chat_group.dart';
import '../../models/message.dart';
import '../../providers/chat_provider.dart';
import '../../services/auth_service.dart';

class GeneralChatView extends ConsumerStatefulWidget {
  final ChatGroup group;

  const GeneralChatView({super.key, required this.group});

  @override
  ConsumerState<GeneralChatView> createState() => _GeneralChatViewState();
}

class _GeneralChatViewState extends ConsumerState<GeneralChatView> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  final _imagePicker = ImagePicker();
  String? _currentUserId;

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
  }

  Future<void> _loadCurrentUser() async {
    final userId = await AuthService().getUserId();
    setState(() => _currentUserId = userId);
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chatId = widget.group.id; // Already a string

    final messagesAsync = ref.watch(chatMessagesProvider(chatId));

    return Column(
      children: [
        Expanded(
          child: messagesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: ${error.toString()}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => ref.read(chatMessagesProvider(chatId).notifier).loadMessages(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
            data: (messages) => messages.isEmpty
                ? const Center(child: Text('No messages yet. Start the conversation!'))
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final message = messages[index];
                      final isMe = message.senderId == _currentUserId;
                      return _buildMessageBubble(message, isMe);
                    },
                  ),
          ),
        ),
        _buildChatInput(context, chatId),
      ],
    );
  }

  Widget _buildMessageBubble(Message message, bool isMe) {
    return Padding(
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    gradient: isMe
                        ? const LinearGradient(
                            colors: [Color(0xFF6C5CE7), Color(0xFF764BA2)],
                          )
                        : null,
                    color: isMe ? null : Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(20),
                      topRight: const Radius.circular(20),
                      bottomLeft: Radius.circular(isMe ? 20 : 4),
                      bottomRight: Radius.circular(isMe ? 4 : 20),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 5,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    message.content,
                    style: TextStyle(
                      color: isMe ? Colors.white : Colors.black87,
                      fontSize: 15,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 4, left: 8, right: 8),
                  child: Text(
                    DateFormat('HH:mm').format(message.timestamp),
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[500],
                    ),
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
    );
  }

  Widget _buildChatInput(BuildContext context, String chatId) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            color: const Color(0xFF6C5CE7),
            onPressed: () => _showMediaPicker(context, chatId),
          ),
          Expanded(
            child: TextField(
              controller: _messageController,
              decoration: InputDecoration(
                hintText: 'Type a message...',
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
              ),
              onSubmitted: (_) => _sendMessage(chatId),
            ),
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            backgroundColor: const Color(0xFF6C5CE7),
            child: IconButton(
              icon: const Icon(Icons.send, color: Colors.white),
              onPressed: () => _sendMessage(chatId),
            ),
          ),
        ],
      ),
    );
  }

  void _showMediaPicker(BuildContext context, String chatId) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildMediaOption(
                          icon: Icons.photo_library,
                          label: 'Gallery',
                          color: Colors.purple,
                          onTap: () {
                            Navigator.pop(context);
                            _pickImageFromGallery(chatId);
                          },
                        ),
                        _buildMediaOption(
                          icon: Icons.camera_alt,
                          label: 'Camera',
                          color: Colors.blue,
                          onTap: () {
                            Navigator.pop(context);
                            _pickImageFromCamera(chatId);
                          },
                        ),
                        _buildMediaOption(
                          icon: Icons.videocam,
                          label: 'Video',
                          color: Colors.red,
                          onTap: () {
                            Navigator.pop(context);
                            _pickVideo(chatId);
                          },
                        ),
                        _buildMediaOption(
                          icon: Icons.insert_drive_file,
                          label: 'Document',
                          color: Colors.orange,
                          onTap: () {
                            Navigator.pop(context);
                            _pickDocument(chatId);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildMediaOption(
                          icon: Icons.mic,
                          label: 'Voice',
                          color: Colors.green,
                          onTap: () {
                            Navigator.pop(context);
                            _recordVoice(chatId);
                          },
                        ),
                        _buildMediaOption(
                          icon: Icons.location_on,
                          label: 'Location',
                          color: Colors.teal,
                          onTap: () {
                            Navigator.pop(context);
                            _shareLocation(chatId);
                          },
                        ),
                        _buildMediaOption(
                          icon: Icons.person,
                          label: 'Contact',
                          color: Colors.indigo,
                          onTap: () {
                            Navigator.pop(context);
                            _shareContact(chatId);
                          },
                        ),
                        _buildMediaOption(
                          icon: Icons.music_note,
                          label: 'Audio',
                          color: Colors.pink,
                          onTap: () {
                            Navigator.pop(context);
                            _pickAudio(chatId);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMediaOption({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImageFromGallery(String chatId) async {
    // Request storage permission
    final status = await Permission.photos.request();
    
    if (!status.isGranted) {
      if (mounted) {
        _showSnackBar('Storage permission is required to pick images', isError: true);
        // Show settings dialog
        _showPermissionDialog('Storage');
      }
      return;
    }

    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null && mounted) {
        _showSnackBar('Image selected: ${image.name}');
        // TODO: Upload image and send message
        // For now, just show a placeholder message
        await _sendMessage(chatId, messageType: 'image', content: '📷 Image: ${image.name}');
      }
    } on Exception catch (e) {
      if (mounted) {
        _showSnackBar('Failed to pick image', isError: true);
      }
      debugPrint('Image picker error: $e');
    }
  }

  Future<void> _pickImageFromCamera(String chatId) async {
    // Request camera permission
    final status = await Permission.camera.request();
    
    if (!status.isGranted) {
      if (mounted) {
        _showSnackBar('Camera permission is required', isError: true);
        _showPermissionDialog('Camera');
      }
      return;
    }

    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null && mounted) {
        _showSnackBar('Photo captured: ${image.name}');
        // TODO: Upload image and send message
        await _sendMessage(chatId, messageType: 'image', content: '📷 Photo: ${image.name}');
      }
    } on Exception catch (e) {
      if (mounted) {
        _showSnackBar('Failed to capture photo', isError: true);
      }
      debugPrint('Camera error: $e');
    }
  }

  Future<void> _pickVideo(String chatId) async {
    // Request storage permission
    final status = await Permission.photos.request();
    
    if (!status.isGranted) {
      if (mounted) {
        _showSnackBar('Storage permission is required', isError: true);
        _showPermissionDialog('Storage');
      }
      return;
    }

    try {
      final XFile? video = await _imagePicker.pickVideo(
        source: ImageSource.gallery,
        maxDuration: const Duration(minutes: 5),
      );

      if (video != null && mounted) {
        _showSnackBar('Video selected: ${video.name}');
        // TODO: Upload video and send message
        await _sendMessage(chatId, messageType: 'video', content: '🎥 Video: ${video.name}');
      }
    } on Exception catch (e) {
      if (mounted) {
        _showSnackBar('Failed to pick video', isError: true);
      }
      debugPrint('Video picker error: $e');
    }
  }

  Future<void> _pickDocument(String chatId) async {
    // Request storage permission
    final status = await Permission.storage.request();
    
    if (!status.isGranted) {
      if (mounted) {
        _showSnackBar('Storage permission is required', isError: true);
        _showPermissionDialog('Storage');
      }
      return;
    }

    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'txt', 'xls', 'xlsx', 'ppt', 'pptx'],
      );

      if (result != null && result.files.isNotEmpty && mounted) {
        final file = result.files.first;
        _showSnackBar('Document selected: ${file.name}');
        // TODO: Upload document and send message
        await _sendMessage(chatId, messageType: 'document', content: '📄 ${file.name}');
      }
    } on Exception catch (e) {
      if (mounted) {
        _showSnackBar('Failed to pick document', isError: true);
      }
      debugPrint('Document picker error: $e');
    }
  }

  Future<void> _pickAudio(String chatId) async {
    // Request storage permission
    final status = await Permission.storage.request();
    
    if (!status.isGranted) {
      if (mounted) {
        _showSnackBar('Storage permission is required', isError: true);
        _showPermissionDialog('Storage');
      }
      return;
    }

    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.audio,
      );

      if (result != null && result.files.isNotEmpty && mounted) {
        final file = result.files.first;
        _showSnackBar('Audio selected: ${file.name}');
        // TODO: Upload audio and send message
        await _sendMessage(chatId, messageType: 'audio', content: '🎵 ${file.name}');
      }
    } on Exception catch (e) {
      if (mounted) {
        _showSnackBar('Failed to pick audio', isError: true);
      }
      debugPrint('Audio picker error: $e');
    }
  }

  Future<void> _recordVoice(String chatId) async {
    // Request microphone permission
    final status = await Permission.microphone.request();
    
    if (!status.isGranted) {
      if (mounted) {
        _showSnackBar('Microphone permission is required', isError: true);
        _showPermissionDialog('Microphone');
      }
      return;
    }

    _showSnackBar('Voice recording feature coming soon!');
    // TODO: Implement voice recording
  }

  void _showPermissionDialog(String permissionName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$permissionName Permission Required'),
        content: Text(
          'MyChat needs $permissionName permission to work properly. '
          'Please grant the permission in app settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  Future<void> _shareLocation(String chatId) async {
    _showSnackBar('Location sharing feature coming soon!');
    // TODO: Implement location sharing
  }

  Future<void> _shareContact(String chatId) async {
    _showSnackBar('Contact sharing feature coming soon!');
    // TODO: Implement contact sharing
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Colors.red : null,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _sendMessage(String chatId, {String? messageType, String? content}) async {
    final text = content ?? _messageController.text.trim();
    if (text.isEmpty) return;

    try {
      await ref.read(chatMessagesProvider(chatId).notifier).sendMessage(
            content: text,
            messageType: messageType ?? 'text',
          );

      if (content == null) {
        _messageController.clear();
      }

      // Scroll to bottom
      Future.delayed(const Duration(milliseconds: 100), () {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to send message: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
