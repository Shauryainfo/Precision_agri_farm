import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../generated/app_localizations.dart';

class AgronomistRecentActivities extends StatelessWidget {
  const AgronomistRecentActivities({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.recentActivities,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: theme.textTheme.titleLarge?.color,
          ),
        ),
        const SizedBox(height: 16),
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('agronomist_activities')
              .orderBy('timestamp', descending: true)
              .limit(5)
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final activities = snapshot.data!.docs;
            if (activities.isEmpty) {
              return Card(
                color: theme.cardColor,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    AppLocalizations.of(context)!.noRecentActivities,
                    style: TextStyle(color: theme.textTheme.bodySmall?.color),
                  ),
                ),
              );
            }

            return Column(
              children: activities.map((doc) {
                final data = doc.data() as Map<String, dynamic>;
                return _buildActivityCard(context, data);
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildActivityCard(BuildContext context, Map<String, dynamic> data) {
    final theme = Theme.of(context);
    final activityType = data['type'] ?? 'general';
    final title = data['title'] ?? AppLocalizations.of(context)!.activity;
    final description = data['description'] ?? '';
    final timestamp = data['timestamp'] as Timestamp?;
    final status = data['status'] ?? 'completed';

    IconData icon;
    Color color;

    switch (activityType) {
      case 'crop':
        icon = Icons.agriculture;
        color = theme.colorScheme.primary;
        break;
      case 'soil':
        icon = Icons.eco;
        color = theme.colorScheme.secondary;
        break;
      case 'pest':
        icon = Icons.bug_report;
        color = theme.colorScheme.error;
        break;
      case 'irrigation':
        icon = Icons.water_drop;
        color = theme.colorScheme.tertiary;
        break;
      default:
        icon = Icons.info;
        color = theme.colorScheme.onSurface.withOpacity(0.6);
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: theme.brightness == Brightness.dark ? 4 : 1,
      color: theme.cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: theme.textTheme.titleMedium?.color,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (description.isNotEmpty)
              Text(
                description,
                style: TextStyle(
                  fontSize: 12,
                  color: theme.textTheme.bodySmall?.color,
                ),
              ),
            const SizedBox(height: 4),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: _getStatusColor(theme, status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    status.toUpperCase(),
                    style: TextStyle(
                      fontSize: 10,
                      color: _getStatusColor(theme, status),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const Spacer(),
                if (timestamp != null)
                  Text(
                    _formatTimestamp(context, timestamp),
                    style: TextStyle(
                      fontSize: 10,
                      color: theme.textTheme.bodySmall?.color?.withOpacity(0.7),
                    ),
                  ),
              ],
            ),
          ],
        ),
        contentPadding: const EdgeInsets.all(12),
      ),
    );
  }

  Color _getStatusColor(ThemeData theme, String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return theme.colorScheme.primary;
      case 'pending':
        return theme.colorScheme.tertiary;
      case 'failed':
        return theme.colorScheme.error;
      default:
        return theme.colorScheme.onSurface.withOpacity(0.6);
    }
  }

  String _formatTimestamp(BuildContext context, Timestamp timestamp) {
    final now = DateTime.now();
    final activityTime = timestamp.toDate();
    final difference = now.difference(activityTime);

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
} 