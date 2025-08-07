import 'package:flutter/material.dart';

class FieldDetailPage extends StatelessWidget {
  final String fieldId;

  const FieldDetailPage({super.key, required this.fieldId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Field Details - $fieldId')),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.landscape, size: 64, color: Colors.green),
            SizedBox(height: 16),
            Text(
              'Field Details',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
