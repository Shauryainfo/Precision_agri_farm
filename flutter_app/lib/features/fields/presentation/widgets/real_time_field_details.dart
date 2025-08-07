import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class RealTimeFieldDetails extends StatefulWidget {
  final Map<String, dynamic> fieldData;

  const RealTimeFieldDetails({
    super.key,
    required this.fieldData,
  });

  @override
  State<RealTimeFieldDetails> createState() => _RealTimeFieldDetailsState();
}

class _RealTimeFieldDetailsState extends State<RealTimeFieldDetails> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Field Details'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFieldInfoCard(),
                  const SizedBox(height: 16),
                  _buildSensorDataCard(),
                  const SizedBox(height: 16),
                  _buildAnalyticsCard(),
                ],
              ),
            ),
    );
  }

  Widget _buildFieldInfoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Field Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Name', widget.fieldData['name'] ?? 'N/A'),
            _buildInfoRow('Location', widget.fieldData['location'] ?? 'N/A'),
            _buildInfoRow('Area', '${widget.fieldData['area'] ?? 'N/A'} ${widget.fieldData['areaUnit'] ?? 'hectares'}'),
            _buildInfoRow('Crop Type', widget.fieldData['cropType'] ?? 'N/A'),
            _buildInfoRow('Soil Type', widget.fieldData['soilType'] ?? 'N/A'),
          ],
        ),
      ),
    );
  }

  Widget _buildSensorDataCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Sensor Data',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Temperature', '25°C'),
            _buildInfoRow('Humidity', '65%'),
            _buildInfoRow('Soil Moisture', '45%'),
            _buildInfoRow('pH Level', '6.5'),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalyticsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Analytics',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Growth Stage', 'Vegetative'),
            _buildInfoRow('Health Score', '85%'),
            _buildInfoRow('Yield Prediction', '2.5 tons/ha'),
            _buildInfoRow('Last Updated', '2 hours ago'),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              color: Colors.grey,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
} 