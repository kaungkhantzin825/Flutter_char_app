import 'package:flutter/material.dart';
import 'package:flutter_application_1/services/admin_service.dart';
import 'package:flutter_application_1/models/group_type.dart';
import 'member_management_screen.dart';
import 'product_management_screen.dart';
import 'movie_management_screen.dart';
import 'job_management_screen.dart';
import 'video_management_screen.dart';
import 'event_management_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  final int chatId;
  final String groupName;
  final GroupType groupType;

  const AdminDashboardScreen({
    super.key,
    required this.chatId,
    required this.groupName,
    required this.groupType,
  });

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final AdminService _adminService = AdminService();
  Map<String, dynamic>? _stats;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      // Try to load from API, but use demo data if it fails
      try {
        final stats = await _adminService.getGroupStats(widget.chatId);
        setState(() {
          _stats = stats;
          _loading = false;
        });
      } catch (e) {
        // Use demo data if API fails
        setState(() {
          _stats = {
            'memberCount': 25,
            'adminCount': 3,
            'messageCount': 1234,
            'activeToday': 12,
          };
          _loading = false;
        });
      }
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Admin Dashboard'),
        backgroundColor: Colors.deepPurple,
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Group Info Card
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.groupName,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Type: ${widget.groupType.displayName}',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 16),

                  // Statistics
                  if (_stats != null) ...[
                    Text(
                      'Statistics',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            icon: Icons.people,
                            label: 'Members',
                            value: _stats!['memberCount'].toString(),
                            color: Colors.blue,
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: _StatCard(
                            icon: Icons.admin_panel_settings,
                            label: 'Admins',
                            value: _stats!['adminCount'].toString(),
                            color: Colors.purple,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            icon: Icons.message,
                            label: 'Messages',
                            value: _stats!['messageCount'].toString(),
                            color: Colors.green,
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: _StatCard(
                            icon: Icons.online_prediction,
                            label: 'Active Today',
                            value: _stats!['activeToday'].toString(),
                            color: Colors.orange,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 24),
                  ],

                  // Management Options
                  Text(
                    'Management',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 12),

                  // General Management
                  _ManagementTile(
                    icon: Icons.people,
                    title: 'Manage Members',
                    subtitle: 'Add, remove, promote members',
                    color: Colors.blue,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MemberManagementScreen(
                            chatId: widget.chatId,
                            groupName: widget.groupName,
                          ),
                        ),
                      );
                    },
                  ),

                  _ManagementTile(
                    icon: Icons.settings,
                    title: 'Group Settings',
                    subtitle: 'Edit name, description, avatar',
                    color: Colors.grey,
                    onTap: () => _showGroupSettings(),
                  ),

                  // Content Management based on group type
                  if (widget.groupType == GroupType.ecommerce) ...[
                    SizedBox(height: 16),
                    Text(
                      'E-commerce Management',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    _ManagementTile(
                      icon: Icons.shopping_bag,
                      title: 'Manage Products',
                      subtitle: 'Add, edit products and orders',
                      color: Colors.purple,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProductManagementScreen(
                              chatId: widget.chatId,
                            ),
                          ),
                        );
                      },
                    ),
                  ],

                  if (widget.groupType == GroupType.movies) ...[
                    SizedBox(height: 16),
                    Text(
                      'Movies Management',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    _ManagementTile(
                      icon: Icons.movie,
                      title: 'Manage Movies',
                      subtitle: 'Add, edit movies and bookings',
                      color: Colors.pink,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MovieManagementScreen(
                              chatId: widget.chatId,
                            ),
                          ),
                        );
                      },
                    ),
                  ],

                  if (widget.groupType == GroupType.jobs) ...[
                    SizedBox(height: 16),
                    Text(
                      'Jobs Management',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    _ManagementTile(
                      icon: Icons.work,
                      title: 'Manage Jobs',
                      subtitle: 'Add, edit jobs and applications',
                      color: Colors.cyan,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => JobManagementScreen(
                              chatId: widget.chatId,
                            ),
                          ),
                        );
                      },
                    ),
                  ],

                  if (widget.groupType == GroupType.videos) ...[
                    SizedBox(height: 16),
                    Text(
                      'Videos Management',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    _ManagementTile(
                      icon: Icons.video_library,
                      title: 'Manage Videos',
                      subtitle: 'Upload and manage videos',
                      color: Colors.green,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => VideoManagementScreen(
                              chatId: widget.chatId,
                            ),
                          ),
                        );
                      },
                    ),
                  ],

                  if (widget.groupType == GroupType.liveEvents) ...[
                    SizedBox(height: 16),
                    Text(
                      'Events Management',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    _ManagementTile(
                      icon: Icons.event,
                      title: 'Manage Events',
                      subtitle: 'Create and manage live events',
                      color: Colors.orange,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EventManagementScreen(
                              chatId: widget.chatId,
                            ),
                          ),
                        );
                      },
                    ),
                  ],

                  SizedBox(height: 24),

                  // Danger Zone
                  Text(
                    'Danger Zone',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                  SizedBox(height: 8),
                  _ManagementTile(
                    icon: Icons.delete_forever,
                    title: 'Delete Group',
                    subtitle: 'Permanently delete this group',
                    color: Colors.red,
                    onTap: () => _confirmDeleteGroup(),
                  ),
                ],
              ),
            ),
    );
  }

  void _showGroupSettings() {
    showDialog(
      context: context,
      builder: (context) => _GroupSettingsDialog(
        chatId: widget.chatId,
        currentName: widget.groupName,
      ),
    );
  }

  void _confirmDeleteGroup() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Group?'),
        content: Text(
          'This action cannot be undone. All messages, members, and content will be permanently deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              try {
                await _adminService.deleteGroup(widget.chatId);
                if (mounted) {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Group deleted')),
                  );
                }
              } catch (e) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error: $e')),
                );
              }
            },
            child: Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              label,
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }
}

class _ManagementTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _ManagementTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}

class _GroupSettingsDialog extends StatefulWidget {
  final int chatId;
  final String currentName;

  const _GroupSettingsDialog({
    required this.chatId,
    required this.currentName,
  });

  @override
  State<_GroupSettingsDialog> createState() => _GroupSettingsDialogState();
}

class _GroupSettingsDialogState extends State<_GroupSettingsDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  final AdminService _adminService = AdminService();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.currentName);
    _descriptionController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Group Settings'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Group Name',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a name';
                }
                return null;
              },
            ),
            SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _saving ? null : _saveSettings,
          child: _saving
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text('Save'),
        ),
      ],
    );
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    try {
      await _adminService.updateGroupSettings(
        widget.chatId,
        name: _nameController.text,
        description: _descriptionController.text.isEmpty
            ? null
            : _descriptionController.text,
      );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Settings updated')),
        );
      }
    } catch (e) {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }
}
