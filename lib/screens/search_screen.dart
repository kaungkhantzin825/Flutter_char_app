import 'package:flutter/material.dart';
import '../services/user_service.dart';
import 'chat_screen.dart';
import '../models/chat_group.dart';
import '../models/group_type.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> with SingleTickerProviderStateMixin {
  final _userService = UserService();
  final _searchController = TextEditingController();
  
  late TabController _tabController;
  
  List<dynamic> _userResults = [];
  List<dynamic> _chatResults = [];
  bool _isLoading = false;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _performSearch(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _userResults = [];
        _chatResults = [];
        _searchQuery = '';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _searchQuery = query;
    });

    try {
      final users = await _userService.searchUsers(query);
      final chats = await _userService.searchChats(query);
      
      setState(() {
        _userResults = users;
        _chatResults = chats;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Search failed: $e')),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Search users or groups...',
            border: InputBorder.none,
            hintStyle: TextStyle(color: Colors.grey[400]),
          ),
          onChanged: (value) {
            // Debounce search
            Future.delayed(const Duration(milliseconds: 500), () {
              if (_searchController.text == value) {
                _performSearch(value);
              }
            });
          },
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: const Color(0xFF6C5CE7),
          unselectedLabelColor: Colors.grey,
          indicatorColor: const Color(0xFF6C5CE7),
          tabs: [
            Tab(
              icon: const Icon(Icons.person),
              text: 'Users (${_userResults.length})',
            ),
            Tab(
              icon: const Icon(Icons.group),
              text: 'Groups (${_chatResults.length})',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Users Tab
          _buildUsersTab(),
          // Groups Tab
          _buildGroupsTab(),
        ],
      ),
    );
  }

  Widget _buildUsersTab() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_searchQuery.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search, size: 64, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(
              'Search for users',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Text(
              'Try searching by username or name',
              style: TextStyle(fontSize: 14, color: Colors.grey[400]),
            ),
          ],
        ),
      );
    }

    if (_userResults.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person_off, size: 64, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(
              'No users found',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: _userResults.length,
      itemBuilder: (context, index) {
        final user = _userResults[index];
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: const Color(0xFF6C5CE7).withValues(alpha: 0.1),
            child: Text(
              user['avatar'] ?? '👤',
              style: const TextStyle(fontSize: 24),
            ),
          ),
          title: Text(
            user['full_name'] ?? 'Unknown',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('@${user['username']}'),
              if (user['bio'] != null && user['bio'].toString().isNotEmpty)
                Text(
                  user['bio'],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
            ],
          ),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: user['status'] == 'online' ? Colors.green : Colors.grey[300],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              user['status'] ?? 'offline',
              style: TextStyle(
                fontSize: 12,
                color: user['status'] == 'online' ? Colors.white : Colors.grey[700],
              ),
            ),
          ),
          onTap: () {
            // TODO: Navigate to user profile or start chat
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Start chat with ${user['full_name']}')),
            );
          },
        );
      },
    );
  }

  Widget _buildGroupsTab() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_searchQuery.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search, size: 64, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(
              'Search for groups',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Text(
              'Find groups you\'re a member of',
              style: TextStyle(fontSize: 14, color: Colors.grey[400]),
            ),
          ],
        ),
      );
    }

    if (_chatResults.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.group_off, size: 64, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(
              'No groups found',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: _chatResults.length,
      itemBuilder: (context, index) {
        final chat = _chatResults[index];
        final groupType = _parseGroupType(chat['group_type']);
        final icon = _getGroupIcon(groupType);
        
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: _getGroupColor(groupType).withValues(alpha: 0.1),
            child: Text(icon, style: const TextStyle(fontSize: 24)),
          ),
          title: Text(
            chat['name'] ?? 'Unnamed Group',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${chat['member_count']} members • ${_getGroupTypeLabel(groupType)}'),
              if (chat['description'] != null && chat['description'].toString().isNotEmpty)
                Text(
                  chat['description'],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
            ],
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            // Navigate to chat
            final chatGroup = ChatGroup(
              id: chat['id'].toString(),
              name: chat['name'] ?? 'Unnamed Group',
              description: chat['description'] ?? '',
              type: groupType,
              avatarUrl: chat['avatar'] ?? icon,
              memberCount: chat['member_count'] ?? 0,
              createdAt: DateTime.now(),
              messages: [],
            );
            
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ChatScreen(group: chatGroup),
              ),
            );
          },
        );
      },
    );
  }

  GroupType _parseGroupType(String? type) {
    switch (type?.toLowerCase()) {
      case 'ecommerce':
        return GroupType.ecommerce;
      case 'movies':
        return GroupType.movies;
      case 'jobs':
        return GroupType.jobs;
      case 'videos':
        return GroupType.videos;
      case 'live_events':
      case 'liveevents':
        return GroupType.liveEvents;
      default:
        return GroupType.general;
    }
  }

  String _getGroupIcon(GroupType type) {
    switch (type) {
      case GroupType.ecommerce:
        return '🛍️';
      case GroupType.movies:
        return '🎬';
      case GroupType.jobs:
        return '💼';
      case GroupType.videos:
        return '📹';
      case GroupType.liveEvents:
        return '🎤';
      default:
        return '💬';
    }
  }

  Color _getGroupColor(GroupType type) {
    switch (type) {
      case GroupType.ecommerce:
        return Colors.orange;
      case GroupType.movies:
        return Colors.red;
      case GroupType.jobs:
        return Colors.blue;
      case GroupType.videos:
        return Colors.purple;
      case GroupType.liveEvents:
        return Colors.pink;
      default:
        return const Color(0xFF6C5CE7);
    }
  }

  String _getGroupTypeLabel(GroupType type) {
    switch (type) {
      case GroupType.ecommerce:
        return 'E-commerce';
      case GroupType.movies:
        return 'Movies';
      case GroupType.jobs:
        return 'Jobs';
      case GroupType.videos:
        return 'Videos';
      case GroupType.liveEvents:
        return 'Live Events';
      default:
        return 'General';
    }
  }
}
