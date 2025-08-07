import 'package:flutter/material.dart';
import 'package:precision_agri_farm/generated/app_localizations.dart';

class WeatherInsightsPage extends StatelessWidget {
  const WeatherInsightsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
              appBar: AppBar(title: Text(l10n?.weatherInsights ?? 'Weather Insights')),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.wb_sunny, size: 64, color: Colors.orange),
            SizedBox(height: 16),
            Text(
              'Weather Insights',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'Weather forecasts and farming insights',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
