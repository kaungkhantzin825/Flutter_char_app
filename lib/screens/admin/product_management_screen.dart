import 'package:flutter/material.dart';

class ProductManagementScreen extends StatelessWidget {
  final int chatId;

  const ProductManagementScreen({super.key, required this.chatId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Manage Products'),
        backgroundColor: Colors.purple,
      ),
      body: Center(
        child: Text('Product Management - Coming Soon'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Add product
        },
        child: Icon(Icons.add),
      ),
    );
  }
}
