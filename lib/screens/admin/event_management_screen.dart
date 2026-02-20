import 'package:flutter/material.dart';

class EventManagementScreen extends StatelessWidget {
  final int chatId;

  const EventManagementScreen({super.key, required this.chatId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Manage Events'),
        backgroundColor: Colors.orange,
      ),
      body: Center(
        child: Text('Event Management - Coming Soon'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Add event
        },
        child: Icon(Icons.add),
      ),
    );
  }
}
