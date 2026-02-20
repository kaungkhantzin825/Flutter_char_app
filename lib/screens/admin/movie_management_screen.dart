import 'package:flutter/material.dart';

class MovieManagementScreen extends StatelessWidget {
  final int chatId;

  const MovieManagementScreen({super.key, required this.chatId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Manage Movies'),
        backgroundColor: Colors.pink,
      ),
      body: Center(
        child: Text('Movie Management - Coming Soon'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Add movie
        },
        child: Icon(Icons.add),
      ),
    );
  }
}
