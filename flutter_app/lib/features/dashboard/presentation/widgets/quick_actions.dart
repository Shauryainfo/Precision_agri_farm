import 'package:flutter/material.dart';
import 'package:precision_agri_farm/features/sensors/presentation/pages/iot_sensors_page.dart';
import 'package:precision_agri_farm/features/fields/presentation/widgets/add_field_dialog.dart';
import 'package:precision_agri_farm/features/weather/presentation/pages/weather_insights_page.dart';
import 'package:precision_agri_farm/features/fertilizer/presentation/pages/fertilizer_management_page.dart';
import 'package:precision_agri_farm/features/reports/presentation/pages/reports_page.dart';
import 'package:precision_agri_farm/features/irrigation/presentation/pages/irrigation_control_page.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:precision_agri_farm/generated/app_localizations.dart';

class QuickActionsWidget extends StatelessWidget {
  const QuickActionsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final actions = _getQuickActions(context, l10n);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n?.quickActions ?? 'Quick Actions',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.more_vert),
                      onPressed: () {
                        // TODO: Show more actions
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: actions.map((action) => SizedBox(
                    width: (constraints.maxWidth - 12) / 2,
                    child: _buildActionCard(action),
                  )).toList(),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildActionCard(QuickAction action) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: action.onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: action.color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Icon(
                  action.icon,
                  color: action.color,
                  size: 24,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                action.title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                action.subtitle,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 11,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<QuickAction> _getQuickActions(BuildContext context, AppLocalizations? l10n) {
    return [
      QuickAction(
        title: l10n?.startIrrigation ?? 'Start Irrigation',
        subtitle: l10n?.activateIrrigationSystem ?? 'Activate irrigation system',
        icon: Icons.water_drop,
        color: AppTheme.primaryCyan,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const IrrigationControlPage(),
            ),
          );
        },
      ),
      QuickAction(
        title: l10n?.checkSensors ?? 'Check Sensors',
        subtitle: l10n?.viewSensorReadings ?? 'View sensor readings',
        icon: Icons.sensors,
        color: AppTheme.primaryBlue,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const IoTSensorsPage(),
            ),
          );
        },
      ),
      QuickAction(
        title: l10n?.addField ?? 'Add Field',
        subtitle: l10n?.registerNewField ?? 'Register new field',
        icon: Icons.add_location,
        color: AppTheme.primaryGreen,
        onTap: () {
          showDialog(
            context: context,
            builder: (context) => const AddFieldDialog(),
          );
        },
      ),
      QuickAction(
        title: l10n?.weather ?? 'Weather',
        subtitle: l10n?.checkWeatherForecast ?? 'Check weather forecast',
        icon: Icons.cloud,
        color: AppTheme.primaryOrange,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const WeatherInsightsPage(),
            ),
          );
        },
      ),
      QuickAction(
        title: l10n?.fertilizer ?? 'Fertilizer',
        subtitle: l10n?.manageFertilizer ?? 'Manage fertilizer',
        icon: Icons.eco,
        color: Colors.green,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const FertilizerManagementPage(),
            ),
          );
        },
      ),
      QuickAction(
        title: l10n?.reports ?? 'Reports',
        subtitle: l10n?.generateReports ?? 'Generate reports',
        icon: Icons.assessment,
        color: Colors.purple,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ReportsPage(),
            ),
          );
        },
      ),
    ];
  }
}

class QuickAction {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  QuickAction({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });
}
