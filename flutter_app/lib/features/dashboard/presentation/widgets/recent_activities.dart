import 'package:flutter/material.dart';
import '../../../../generated/app_localizations.dart';
import '../../../../core/theme/app_theme.dart';

class RecentActivitiesWidget extends StatelessWidget {
  const RecentActivitiesWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final activities = _getRecentActivities(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppLocalizations.of(context)!.recentActivities,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    // TODO: Navigate to full activities list
                  },
                  child: Text(
                    AppLocalizations.of(context)!.viewAll,
                    style: const TextStyle(
                      color: AppTheme.primaryGreen,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...activities.map((activity) => _buildActivityItem(activity)),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityItem(ActivityItem activity) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: activity.color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              activity.icon,
              color: activity.color,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  activity.description,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            activity.time,
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  List<ActivityItem> _getRecentActivities(BuildContext context) {
    return [
      ActivityItem(
        title: AppLocalizations.of(context)!.irrigationStarted,
        description: AppLocalizations.of(context)!.fieldIrrigationSystemActivated,
        time: AppLocalizations.of(context)!.minutesAgo(2),
        icon: Icons.water_drop,
        color: AppTheme.primaryCyan,
      ),
      ActivityItem(
        title: AppLocalizations.of(context)!.sensorAlert,
        description: AppLocalizations.of(context)!.soilMoistureLowInField,
        time: AppLocalizations.of(context)!.minutesAgo(15),
        icon: Icons.warning,
        color: AppTheme.primaryOrange,
      ),
      ActivityItem(
        title: AppLocalizations.of(context)!.fertilizerApplied,
        description: AppLocalizations.of(context)!.npkFertilizerAppliedToField,
        time: AppLocalizations.of(context)!.hoursAgo(1),
        icon: Icons.eco,
        color: AppTheme.primaryGreen,
      ),
      ActivityItem(
        title: AppLocalizations.of(context)!.weatherUpdate,
        description: AppLocalizations.of(context)!.rainExpectedInNextHours,
        time: AppLocalizations.of(context)!.hoursAgoPlural(2),
        icon: Icons.cloud,
        color: AppTheme.primaryBlue,
      ),
      ActivityItem(
        title: AppLocalizations.of(context)!.cropHealthCheck,
        description: AppLocalizations.of(context)!.routineHealthCheckCompleted,
        time: AppLocalizations.of(context)!.hoursAgoPlural(3),
        icon: Icons.health_and_safety,
        color: Colors.green,
      ),
    ];
  }
}

class ActivityItem {
  final String title;
  final String description;
  final String time;
  final IconData icon;
  final Color color;

  ActivityItem({
    required this.title,
    required this.description,
    required this.time,
    required this.icon,
    required this.color,
  });
}
