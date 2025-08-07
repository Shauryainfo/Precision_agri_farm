import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class ProfileInfoCard extends StatelessWidget {
  final Map<String, dynamic>? userProfile;
  final VoidCallback onEdit;

  const ProfileInfoCard({
    super.key,
    required this.userProfile,
    required this.onEdit,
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
                  'Profile Information',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit, color: AppTheme.primaryGreen),
                  onPressed: onEdit,
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoRow(
              icon: Icons.person,
              label: 'Full Name',
              value: userProfile?['name'] ?? 'Not set',
            ),
            const Divider(),
            _buildInfoRow(
              icon: Icons.email,
              label: 'Email',
              value: userProfile?['email'] ?? 'Not set',
            ),
            const Divider(),
            _buildInfoRow(
              icon: Icons.phone,
              label: 'Phone',
              value: userProfile?['phone'] ?? 'Not set',
            ),
            const Divider(),
            _buildInfoRow(
              icon: Icons.work,
              label: 'Role',
              value: userProfile?['role'] ?? 'Farmer',
            ),
            const Divider(),
            _buildInfoRow(
              icon: Icons.location_on,
              label: 'Location',
              value: userProfile?['location'] ?? 'Not set',
            ),
            const Divider(),
            _buildInfoRow(
              icon: Icons.calendar_today,
              label: 'Member Since',
              value: _formatDate(userProfile?['createdAt']),
            ),
            if (userProfile?['lastLogin'] != null) ...[
              const Divider(),
              _buildInfoRow(
                icon: Icons.access_time,
                label: 'Last Login',
                value: _formatDate(userProfile?['lastLogin']),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.primaryGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: AppTheme.primaryGreen,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'Not available';
    
    try {
      if (date is String) {
        final parsedDate = DateTime.parse(date);
        return '${parsedDate.day}/${parsedDate.month}/${parsedDate.year}';
      } else if (date is DateTime) {
        return '${date.day}/${date.month}/${date.year}';
      }
    } catch (e) {
      return 'Invalid date';
    }
    
    return 'Not available';
  }
} 