import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class ActivityLogCard extends StatelessWidget {
  final List<Map<String, dynamic>> activityLog;

  const ActivityLogCard({
    super.key,
    required this.activityLog,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Recent Activity',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  '${activityLog.length} activities',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (activityLog.isEmpty)
              _buildEmptyState()
            else
              _buildActivityList(),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Icon(
            Icons.history,
            size: 48,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No Recent Activity',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your activity will appear here',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityList() {
    return Column(
      children: activityLog.take(5).map((activity) {
        return _buildActivityItem(activity);
      }).toList(),
    );
  }

  Widget _buildActivityItem(Map<String, dynamic> activity) {
    final action = activity['action'] ?? 'Unknown';
    final description = activity['description'] ?? '';
    final timestamp = activity['timestamp'];
    final icon = _getActivityIcon(action);
    final color = _getActivityColor(action);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: color,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _formatAction(action),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                if (description.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  _formatTimestamp(timestamp),
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getActivityIcon(String action) {
    switch (action.toUpperCase()) {
      case 'PROFILE_UPDATE':
        return Icons.person;
      case 'PROFILE_PICTURE_UPDATE':
        return Icons.camera_alt;
      case 'NOTIFICATION_SETTINGS_UPDATE':
        return Icons.notifications;
      case 'SECURITY_SETTINGS_UPDATE':
        return Icons.security;
      case 'PASSWORD_CHANGE':
        return Icons.lock;
      case 'LOGIN':
        return Icons.login;
      case 'LOGOUT':
        return Icons.logout;
      case 'FIELD_ADDED':
        return Icons.agriculture;
      case 'FIELD_UPDATED':
        return Icons.edit;
      case 'SENSOR_ADDED':
        return Icons.sensors;
      case 'ACCOUNT_DELETION':
        return Icons.delete_forever;
      default:
        return Icons.info;
    }
  }

  Color _getActivityColor(String action) {
    switch (action.toUpperCase()) {
      case 'PROFILE_UPDATE':
      case 'PROFILE_PICTURE_UPDATE':
        return AppTheme.primaryGreen;
      case 'NOTIFICATION_SETTINGS_UPDATE':
        return AppTheme.primaryBlue;
      case 'SECURITY_SETTINGS_UPDATE':
      case 'PASSWORD_CHANGE':
        return AppTheme.primaryOrange;
      case 'LOGIN':
        return Colors.green;
      case 'LOGOUT':
        return Colors.orange;
      case 'FIELD_ADDED':
      case 'FIELD_UPDATED':
        return AppTheme.primaryGreen;
      case 'SENSOR_ADDED':
        return AppTheme.primaryBlue;
      case 'ACCOUNT_DELETION':
        return Colors.red;
      default:
        return AppTheme.primaryCyan;
    }
  }

  String _formatAction(String action) {
    switch (action.toUpperCase()) {
      case 'PROFILE_UPDATE':
        return 'Profile Updated';
      case 'PROFILE_PICTURE_UPDATE':
        return 'Profile Picture Updated';
      case 'NOTIFICATION_SETTINGS_UPDATE':
        return 'Notification Settings Updated';
      case 'SECURITY_SETTINGS_UPDATE':
        return 'Security Settings Updated';
      case 'PASSWORD_CHANGE':
        return 'Password Changed';
      case 'LOGIN':
        return 'Logged In';
      case 'LOGOUT':
        return 'Logged Out';
      case 'FIELD_ADDED':
        return 'Field Added';
      case 'FIELD_UPDATED':
        return 'Field Updated';
      case 'SENSOR_ADDED':
        return 'Sensor Added';
      case 'ACCOUNT_DELETION':
        return 'Account Deleted';
      default:
        return action.replaceAll('_', ' ').toTitleCase();
    }
  }

  String _formatTimestamp(dynamic timestamp) {
    if (timestamp == null) return 'Unknown time';
    
    try {
      DateTime dateTime;
      if (timestamp is String) {
        dateTime = DateTime.parse(timestamp);
      } else if (timestamp is DateTime) {
        dateTime = timestamp;
      } else {
        return 'Invalid time';
      }
      
      final now = DateTime.now();
      final difference = now.difference(dateTime);
      
      if (difference.inDays > 0) {
        return '${difference.inDays} day${difference.inDays == 1 ? '' : 's'} ago';
      } else if (difference.inHours > 0) {
        return '${difference.inHours} hour${difference.inHours == 1 ? '' : 's'} ago';
      } else if (difference.inMinutes > 0) {
        return '${difference.inMinutes} minute${difference.inMinutes == 1 ? '' : 's'} ago';
      } else {
        return 'Just now';
      }
    } catch (e) {
      return 'Invalid time';
    }
  }
}

extension StringExtension on String {
  String toTitleCase() {
    if (isEmpty) return this;
    return split(' ').map((word) {
      if (word.isEmpty) return word;
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }
} 