import 'package:flutter/material.dart';
import 'package:flutter_application_1/services/admin_service.dart';

class MemberManagementScreen extends StatefulWidget {
  final int chatId;
  final String groupName;

  const MemberManagementScreen({
    super.key,
    required this.chatId,
    required this.groupName,
  });

  @override
  State<MemberManagementScreen> createState() => _MemberManagementScreenState();
}

class _MemberManagementScreenState extends State<MemberManagementScreen> {
  final AdminService _adminService = AdminService();
  List<dynamic> _members = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadMembers();
  }

  Future<void> _loadMembers() async {
    try {
      // Try to load from API, but use demo data if it fails
      try {
        final result = await _adminService.getMembers(widget.chatId);
        setState(() {
          _members = result['members'] as List<dynamic>;
          _loading = false;
        });
      } catch (e) {
        // Use demo data if API fails
        setState(() {
          _members = [
            {
              'id': 1,
              'username': 'admin1',
              'full_name': 'Admin User',
              'role': 'admin',
            },
            {
              'id': 2,
              'username': 'user1',
              'full_name': 'John Doe',
              'role': 'member',
            },
            {
              'id': 3,
              'username': 'user2',
              'full_name': 'Jane Smith',
              'role': 'member',
            },
          ];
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
        title: Text('Manage Members'),
        backgroundColor: Colors.blue,
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator())
          : _members.isEmpty
              ? Center(child: Text('No members found'))
              : ListView.builder(
                  itemCount: _members.length,
                  itemBuilder: (context, index) {
                    final member = _members[index];
                    final isAdmin = member['role'] == 'admin';

                    return Card(
                      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isAdmin ? Colors.purple : Colors.blue,
                          child: Text(
                            (member['full_name'] ?? member['username'] ?? 'U')[0]
                                .toUpperCase(),
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                        title: Text(member['full_name'] ?? member['username'] ?? 'Unknown'),
                        subtitle: Text('@${member['username']}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isAdmin)
                              Chip(
                                label: Text('Admin'),
                                backgroundColor: Colors.purple.withOpacity(0.2),
                                labelStyle: TextStyle(color: Colors.purple),
                              ),
                            PopupMenuButton(
                              itemBuilder: (context) => [
                                if (!isAdmin)
                                  PopupMenuItem(
                                    value: 'promote',
                                    child: Row(
                                      children: [
                                        Icon(Icons.arrow_upward, size: 20),
                                        SizedBox(width: 8),
                                        Text('Promote to Admin'),
                                      ],
                                    ),
                                  ),
                                if (isAdmin)
                                  PopupMenuItem(
                                    value: 'demote',
                                    child: Row(
                                      children: [
                                        Icon(Icons.arrow_downward, size: 20),
                                        SizedBox(width: 8),
                                        Text('Demote to Member'),
                                      ],
                                    ),
                                  ),
                                PopupMenuItem(
                                  value: 'remove',
                                  child: Row(
                                    children: [
                                      Icon(Icons.remove_circle, size: 20, color: Colors.red),
                                      SizedBox(width: 8),
                                      Text('Remove', style: TextStyle(color: Colors.red)),
                                    ],
                                  ),
                                ),
                              ],
                              onSelected: (value) {
                                if (value == 'promote') {
                                  _promoteMember(member['id']);
                                } else if (value == 'demote') {
                                  _demoteMember(member['id']);
                                } else if (value == 'remove') {
                                  _confirmRemoveMember(member['id'], member['username']);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  Future<void> _promoteMember(int userId) async {
    try {
      await _adminService.promoteMember(widget.chatId, userId);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Member promoted to admin')),
      );
      _loadMembers();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> _demoteMember(int userId) async {
    try {
      await _adminService.demoteMember(widget.chatId, userId);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Admin demoted to member')),
      );
      _loadMembers();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  void _confirmRemoveMember(int userId, String username) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Remove Member?'),
        content: Text('Remove @$username from this group?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await _adminService.removeMember(widget.chatId, userId);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Member removed')),
                );
                _loadMembers();
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error: $e')),
                );
              }
            },
            child: Text('Remove', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
