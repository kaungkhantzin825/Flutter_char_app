import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import '../models/chat_group.dart';
import '../providers/groups_provider.dart';

class GroupInfoScreen extends ConsumerWidget {
  final ChatGroup group;

  const GroupInfoScreen({super.key, required this.group});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Group Info'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {},
          ),
        ],
      ),
      body: ListView(
        children: [
          // Group Header
          Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: _getGradientColors(group.type.index),
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Center(
                    child: Text(
                      group.avatarUrl,
                      style: const TextStyle(fontSize: 48),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  group.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  group.description,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  '${group.memberCount} members',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          // Share Options
          _buildSection(
            context,
            'Share Group',
            [
              _buildListTile(
                context,
                Icons.link,
                'Share Link',
                'Invite via link',
                () => _shareLink(context, ref),
              ),
              _buildListTile(
                context,
                Icons.qr_code,
                'QR Code',
                'Show QR code to join',
                () => _showQRCode(context, ref),
              ),
            ],
          ),
          const Divider(),
          // Group Settings
          _buildSection(
            context,
            'Settings',
            [
              _buildListTile(
                context,
                Icons.notifications_outlined,
                'Notifications',
                'Enabled',
                () {},
              ),
              _buildListTile(
                context,
                Icons.push_pin_outlined,
                group.isPinned ? 'Unpin Group' : 'Pin Group',
                group.isPinned ? 'Pinned to top' : 'Pin to top',
                () {
                  ref.read(groupsProvider.notifier).togglePin(group.id);
                  Navigator.pop(context);
                },
              ),
              _buildListTile(
                context,
                Icons.color_lens_outlined,
                'Theme',
                '${group.type.name} group',
                () {},
              ),
            ],
          ),
          const Divider(),
          // Danger Zone
          _buildSection(
            context,
            'Danger Zone',
            [
              _buildListTile(
                context,
                Icons.exit_to_app,
                'Leave Group',
                'Exit this group',
                () {},
                isDestructive: true,
              ),
              _buildListTile(
                context,
                Icons.delete_outline,
                'Delete Group',
                'Permanently delete',
                () => _deleteGroup(context, ref),
                isDestructive: true,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            title.toUpperCase(),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
              letterSpacing: 0.5,
            ),
          ),
        ),
        ...children,
      ],
    );
  }

  Widget _buildListTile(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap, {
    bool isDestructive = false,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isDestructive ? Colors.red : const Color(0xFF6C5CE7),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isDestructive ? Colors.red : null,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  void _shareLink(BuildContext context, WidgetRef ref) {
    String? link = group.inviteLink;
    
    if (link == null) {
      link = ref.read(groupsProvider.notifier).generateInviteLink(group.id);
    }

    Share.share(
      'Join ${group.name} on MyChat!\n\n$link',
      subject: 'Join ${group.name}',
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Invite link shared!')),
    );
  }

  void _showQRCode(BuildContext context, WidgetRef ref) {
    String? link = group.inviteLink;
    
    if (link == null) {
      link = ref.read(groupsProvider.notifier).generateInviteLink(group.id);
    }

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Scan to Join',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                group.name,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: QrImageView(
                  data: link!,
                  version: QrVersions.auto,
                  size: 200,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: link!));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Link copied!')),
                        );
                      },
                      icon: const Icon(Icons.copy),
                      label: const Text('Copy Link'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                      label: const Text('Close'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6C5CE7),
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _deleteGroup(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Group?'),
        content: Text('Are you sure you want to delete "${group.name}"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              ref.read(groupsProvider.notifier).deleteGroup(group.id);
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Close info screen
              Navigator.pop(context); // Close chat screen
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${group.name} deleted')),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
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
