import 'package:flutter/material.dart';

class VideoManagementScreen extends StatelessWidget {
  final int chatId;

  const VideoManagementScreen({super.key, required this.chatId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Manage Videos'),
        backgroundColor: Colors.green,
      ),
      body: Center(
        child: Text('Video Management - Coming Soon'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Add video
        },
        child: Icon(Icons.add),
      ),
    );
  }
}
