import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../generated/app_localizations.dart';

class AdminRecentActivities extends StatelessWidget {
  const AdminRecentActivities({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.recentActivities,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).textTheme.titleLarge?.color,
          ),
        ),
        const SizedBox(height: 16),
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('admin_activities').orderBy('timestamp', descending: true).limit(5).snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final activities = snapshot.data!.docs;
            if (activities.isEmpty) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    AppLocalizations.of(context)!.noRecentActivities,
                    style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color),
                  ),
                ),
              );
            }

            return Column(
              children: activities.map((doc) {
                final data = doc.data() as Map<String, dynamic>;
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.green[100],
                      child: Icon(Icons.info, color: Colors.green[600], size: 20),
                    ),
                    title: Text(data['title'] ?? AppLocalizations.of(context)!.activity),
                    subtitle: Text(data['description'] ?? ''),
                    trailing: Text(
                      _formatTimestamp(context, data['timestamp']),
                      style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color),
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  String _formatTimestamp(BuildContext context, dynamic timestamp) {
    if (timestamp == null) return AppLocalizations.of(context)!.justNow;
    if (timestamp is Timestamp) {
      final now = DateTime.now();
      final time = timestamp.toDate();
      final difference = now.difference(time);
      
      if (difference.inDays > 0) {
        return '${difference.inDays}d ago';
      } else if (difference.inHours > 0) {
        if (difference.inHours == 1) {
          return AppLocalizations.of(context)!.hoursAgo(1);
        } else {
          return AppLocalizations.of(context)!.hoursAgoPlural(difference.inHours);
        }
      } else if (difference.inMinutes > 0) {
        return AppLocalizations.of(context)!.minutesAgo(difference.inMinutes);
      } else {
        return AppLocalizations.of(context)!.justNow;
      }
    }
    return AppLocalizations.of(context)!.justNow;
  }
} 