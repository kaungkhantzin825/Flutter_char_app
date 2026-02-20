import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CallsScreen extends StatelessWidget {
  const CallsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Calls',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {},
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 15,
        itemBuilder: (context, index) {
          final calls = [
            {
              'name': 'Alice Johnson',
              'avatar': '👩',
              'type': 'video',
              'status': 'incoming',
              'time': DateTime.now().subtract(Duration(hours: index)),
            },
            {
              'name': 'Bob Smith',
              'avatar': '👨',
              'type': 'voice',
              'status': 'outgoing',
              'time': DateTime.now().subtract(Duration(hours: index + 1)),
            },
            {
              'name': 'Carol White',
              'avatar': '👩‍🦰',
              'type': 'video',
              'status': 'missed',
              'time': DateTime.now().subtract(Duration(hours: index + 2)),
            },
          ];
          
          final call = calls[index % calls.length];
          final isMissed = call['status'] == 'missed';
          final isVideo = call['type'] == 'video';
          
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              tileColor: Colors.white,
              leading: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.primaries[index % Colors.primaries.length],
                      Colors.primaries[(index + 1) % Colors.primaries.length],
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(
                    call['avatar'] as String,
                    style: const TextStyle(fontSize: 28),
                  ),
                ),
              ),
              title: Text(
                call['name'] as String,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: isMissed ? Colors.red : null,
                ),
              ),
              subtitle: Row(
                children: [
                  Icon(
                    call['status'] == 'incoming'
                        ? Icons.call_received
                        : call['status'] == 'outgoing'
                            ? Icons.call_made
                            : Icons.call_missed,
                    size: 16,
                    color: isMissed ? Colors.red : Colors.grey[600],
                  ),
                  const SizedBox(width: 4),
                  Text(
                    DateFormat('MMM d, HH:mm').format(call['time'] as DateTime),
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
              trailing: IconButton(
                icon: Icon(
                  isVideo ? Icons.videocam : Icons.call,
                  color: const Color(0xFF6C5CE7),
                ),
                onPressed: () {},
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: const Color(0xFF6C5CE7),
        child: const Icon(Icons.add_call),
      ),
    );
  }
}
