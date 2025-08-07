import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/providers/dashboard_provider.dart';
import '../../../../core/models/sensor.dart';
import '../../../../core/services/sensor_service.dart';
import '../../../../generated/app_localizations.dart';

class StatsCardsWidget extends StatelessWidget {
  const StatsCardsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardProvider>(
      builder: (context, dashboardProvider, child) {
        final stats = dashboardProvider.stats;
        
        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            for (final card in [
              StatsCard(
                title: AppLocalizations.of(context)!.activeFields,
                value: '${stats['activeFields'] ?? 0}',
                subtitle: 'of ${stats['totalFields'] ?? 0} total',
                icon: Icons.agriculture,
                color: AppTheme.primaryGreen,
                trend: '+2 this week',
              ),
              StatsCard(
                title: AppLocalizations.of(context)!.totalAreaHectares,
                value: '${(stats['totalArea'] ?? 0.0).toStringAsFixed(1)}',
                subtitle: 'hectares',
                icon: Icons.area_chart,
                color: AppTheme.primaryBlue,
                trend: '+5.2 ha',
              ),
              StatsCard(
                title: AppLocalizations.of(context)!.onlineSensors,
                value: '${stats['onlineSensors'] ?? 0}',
                subtitle: 'of ${stats['totalSensors'] ?? 0} total',
                icon: Icons.sensors,
                color: AppTheme.primaryOrange,
                trend: '98% uptime',
                action: () {
                  showDialog(
                    context: context,
                    builder: (context) {
                      final _formKey = GlobalKey<FormState>();
                      String name = '';
                      String type = 'temperature';
                      String location = '';
                      return AlertDialog(
                        title: Text(AppLocalizations.of(context)!.addSensor),
                        content: Form(
                          key: _formKey,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              TextFormField(
                                decoration: InputDecoration(labelText: AppLocalizations.of(context)!.sensorName),
                                validator: (v) => v == null || v.isEmpty ? AppLocalizations.of(context)!.enterName : null,
                                onSaved: (v) => name = v ?? '',
                              ),
                              DropdownButtonFormField<String>(
                                value: type,
                                items: [
                                  DropdownMenuItem(value: 'temperature', child: Text(AppLocalizations.of(context)!.temperature)),
                                  DropdownMenuItem(value: 'humidity', child: Text(AppLocalizations.of(context)!.humidity)),
                                  DropdownMenuItem(value: 'soil_moisture', child: Text(AppLocalizations.of(context)!.soilMoisture)),
                                  DropdownMenuItem(value: 'ph', child: Text(AppLocalizations.of(context)!.ph)),
                                  DropdownMenuItem(value: 'npk', child: Text(AppLocalizations.of(context)!.npk)),
                                ],
                                onChanged: (v) => type = v ?? 'temperature',
                                decoration: InputDecoration(labelText: AppLocalizations.of(context)!.type),
                              ),
                              TextFormField(
                                decoration: InputDecoration(labelText: AppLocalizations.of(context)!.location),
                                validator: (v) => v == null || v.isEmpty ? AppLocalizations.of(context)!.enterLocation : null,
                                onSaved: (v) => location = v ?? '',
                              ),
                            ],
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: Text(AppLocalizations.of(context)!.cancel),
                          ),
                          ElevatedButton(
                            onPressed: () async {
                              if (_formKey.currentState!.validate()) {
                                _formKey.currentState!.save();
                                final id = DateTime.now().millisecondsSinceEpoch.toString();
                                final sensor = Sensor(
                                  id: id,
                                  name: name,
                                  type: type,
                                  fieldId: '',
                                  location: location,
                                  currentValue: 0.0,
                                  unit: type == 'temperature' ? '°C' : type == 'humidity' ? '%' : '',
                                  status: 'Online',
                                  lastReading: DateTime.now(),
                                  readings: {},
                                  isActive: true,
                                );
                                final result = await SensorService().addSensor(sensor);
                                Navigator.of(context).pop();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(result ? AppLocalizations.of(context)!.sensorAdded : AppLocalizations.of(context)!.failedToAddSensor),
                                  ),
                                );
                              }
                            },
                            child: Text(AppLocalizations.of(context)!.add),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
              StatsCard(
                title: AppLocalizations.of(context)!.avgTemperature,
                value: '${(stats['avgTemperature'] ?? 0.0).toStringAsFixed(1)}°C',
                subtitle: 'across all fields',
                icon: Icons.thermostat,
                color: AppTheme.primaryCyan,
                trend: 'Optimal range',
              ),
            ])
              SizedBox(
                width: 180,
                child: card,
              ),
          ],
        );
      },
    );
  }
}

class StatsCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String trend;
  final VoidCallback? action;

  const StatsCard({
    super.key,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.trend,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: action,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                color.withOpacity(0.1),
                color.withOpacity(0.05),
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        icon,
                        color: color,
                        size: 24,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        trend,
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.green[700],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
