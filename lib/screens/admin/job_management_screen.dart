import 'package:flutter/material.dart';

class JobManagementScreen extends StatelessWidget {
  final int chatId;

  const JobManagementScreen({super.key, required this.chatId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Manage Jobs'),
        backgroundColor: Colors.cyan,
      ),
      body: Center(
        child: Text('Job Management - Coming Soon'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Add job
        },
        child: Icon(Icons.add),
      ),
    );
  }
}
