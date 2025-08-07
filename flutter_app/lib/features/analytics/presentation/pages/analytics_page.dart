import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/theme_provider.dart';
import 'package:intl/intl.dart';
import '../../../../generated/app_localizations.dart';

class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  String _selectedPeriod = '';
  String _selectedField = '';
  bool _isLoading = false;
  
  // Mock analytics data - in real app, this would come from database
  final Map<String, dynamic> _analyticsData = {
    'totalRevenue': 125000.0,
    'totalExpenses': 85000.0,
    'netProfit': 40000.0,
    'totalYield': 45.2,
    'averageYield': 3.8,
    'fertilizerCost': 15000.0,
    'irrigationCost': 8000.0,
    'pestControlCost': 5000.0,
    'laborCost': 25000.0,
    'equipmentCost': 12000.0,
    'seedCost': 10000.0,
  };

  final List<Map<String, dynamic>> _yieldData = [
    {'month': 'Jan', 'wheat': 4.2, 'rice': 6.5, 'cotton': 2.8},
    {'month': 'Feb', 'wheat': 4.5, 'rice': 6.8, 'cotton': 3.1},
    {'month': 'Mar', 'wheat': 4.8, 'rice': 7.2, 'cotton': 3.3},
    {'month': 'Apr', 'wheat': 5.1, 'rice': 7.5, 'cotton': 3.6},
    {'month': 'May', 'wheat': 5.4, 'rice': 7.8, 'cotton': 3.9},
    {'month': 'Jun', 'wheat': 5.7, 'rice': 8.1, 'cotton': 4.2},
  ];

  List<Map<String, dynamic>> get _costBreakdown => [
    {'category': AppLocalizations.of(context)!.fertilizer, 'amount': 15000.0, 'percentage': 17.6},
    {'category': AppLocalizations.of(context)!.irrigation, 'amount': 8000.0, 'percentage': 9.4},
    {'category': AppLocalizations.of(context)!.pestControl, 'amount': 5000.0, 'percentage': 5.9},
    {'category': AppLocalizations.of(context)!.labor, 'amount': 25000.0, 'percentage': 29.4},
    {'category': AppLocalizations.of(context)!.equipment, 'amount': 12000.0, 'percentage': 14.1},
    {'category': AppLocalizations.of(context)!.seeds, 'amount': 10000.0, 'percentage': 11.8},
    {'category': AppLocalizations.of(context)!.other, 'amount': 5000.0, 'percentage': 5.9},
  ];

  final List<Map<String, dynamic>> _fieldPerformance = [
    {
      'field': 'Field A - North',
      'crop': 'Wheat',
      'area': 25.5,
      'yield': 4.2,
      'revenue': 42000.0,
      'cost': 28000.0,
      'profit': 14000.0,
      'roi': 50.0,
      'status': 'Excellent',
    },
    {
      'field': 'Field B - South',
      'crop': 'Rice',
      'area': 18.3,
      'yield': 6.8,
      'revenue': 68000.0,
      'cost': 45000.0,
      'profit': 23000.0,
      'roi': 51.1,
      'status': 'Excellent',
    },
    {
      'field': 'Field C - East',
      'crop': 'Cotton',
      'area': 32.1,
      'yield': 3.6,
      'revenue': 15000.0,
      'cost': 12000.0,
      'profit': 3000.0,
      'roi': 25.0,
      'status': 'Good',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkModeActive(context);
    
    // Initialize dropdown values with localized strings
    if (_selectedPeriod.isEmpty) {
      _selectedPeriod = AppLocalizations.of(context)!.thisMonth;
    }
    if (_selectedField.isEmpty) {
      _selectedField = AppLocalizations.of(context)!.allFields;
    }
    
    return Scaffold(
      backgroundColor: isDarkMode ? const Color(0xFF121212) : Colors.grey[50],
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.analyticsAndReports),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download),
            onPressed: _exportReport,
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _shareReport,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFilterSection(isDarkMode),
                  const SizedBox(height: 16),
                  _buildOverviewCards(isDarkMode),
                  const SizedBox(height: 16),
                  _buildYieldChartSection(isDarkMode),
                  const SizedBox(height: 16),
                  _buildCostAnalysisSection(isDarkMode),
                  const SizedBox(height: 16),
                  _buildFieldPerformanceSection(isDarkMode),
                  const SizedBox(height: 16),
                  _buildROIAnalysisSection(isDarkMode),
                  const SizedBox(height: 16),
                  _buildTrendsSection(isDarkMode),
                ],
              ),
            ),
    );
  }

  Widget _buildFilterSection(bool isDarkMode) {
    return Card(
      elevation: isDarkMode ? 4 : 2,
      color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: DropdownButton<String>(
                value: _selectedPeriod,
                isExpanded: true,
                underline: Container(),
                items: [
                  AppLocalizations.of(context)!.thisWeek,
                  AppLocalizations.of(context)!.thisMonth,
                  AppLocalizations.of(context)!.thisQuarter,
                  AppLocalizations.of(context)!.thisYear,
                  AppLocalizations.of(context)!.lastYear,
                ].map((period) => DropdownMenuItem(
                  value: period,
                  child: Text(period),
                )).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedPeriod = value!;
                  });
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: DropdownButton<String>(
                value: _selectedField,
                isExpanded: true,
                underline: Container(),
                items: [
                  AppLocalizations.of(context)!.allFields,
                  'Field A - North',
                  'Field B - South',
                  'Field C - East',
                ].map((field) => DropdownMenuItem(
                  value: field,
                  child: Text(field),
                )).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedField = value!;
                  });
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewCards(bool isDarkMode) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildOverviewCard(
                AppLocalizations.of(context)!.totalRevenue,
                '₹${NumberFormat('#,##,###').format(_analyticsData['totalRevenue'])}',
                Icons.trending_up,
                Colors.green,
                isDarkMode,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildOverviewCard(
                AppLocalizations.of(context)!.netProfit,
                '₹${NumberFormat('#,##,###').format(_analyticsData['netProfit'])}',
                Icons.account_balance_wallet,
                Colors.blue,
                isDarkMode,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildOverviewCard(
                AppLocalizations.of(context)!.totalYield,
                '${_analyticsData['totalYield']} t',
                Icons.agriculture,
                Colors.orange,
                isDarkMode,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildOverviewCard(
                AppLocalizations.of(context)!.avgYieldPerHa,
                '${_analyticsData['averageYield']} t',
                Icons.analytics,
                Colors.purple,
                isDarkMode,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildOverviewCard(String title, String value, IconData icon, Color color, bool isDarkMode) {
    return Card(
      elevation: isDarkMode ? 4 : 2,
      color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  color: color,
                  size: 24,
                ),
                const Spacer(),
                Icon(
                  Icons.trending_up,
                  color: Colors.green,
                  size: 16,
                ),
                Text(
                  '+12.5%',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
            ),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: isDarkMode ? Colors.white70 : Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildYieldChartSection(bool isDarkMode) {
    return Card(
      elevation: isDarkMode ? 4 : 2,
      color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.show_chart,
                  color: const Color(0xFF2E7D32),
                ),
                const SizedBox(width: 8),
                Text(
                  AppLocalizations.of(context)!.yieldTrends,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: _buildYieldChart(isDarkMode),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildYieldChart(bool isDarkMode) {
    return Container(
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF2A2A2A) : Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.show_chart,
              size: 48,
              color: isDarkMode ? Colors.white70 : Colors.grey[400],
            ),
            const SizedBox(height: 8),
            Text(
              AppLocalizations.of(context)!.interactiveYieldChart,
              style: TextStyle(
                fontSize: 16,
                color: isDarkMode ? Colors.white70 : Colors.grey[600],
              ),
            ),
            Text(
              AppLocalizations.of(context)!.wheatRiceCottonTrends,
              style: TextStyle(
                fontSize: 12,
                color: isDarkMode ? Colors.white54 : Colors.grey[500],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCostAnalysisSection(bool isDarkMode) {
    return Card(
      elevation: isDarkMode ? 4 : 2,
      color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.pie_chart,
                  color: const Color(0xFF2E7D32),
                ),
                const SizedBox(width: 8),
                Text(
                  AppLocalizations.of(context)!.costBreakdown,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ..._costBreakdown.map((cost) => _buildCostItem(cost, isDarkMode)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildCostItem(Map<String, dynamic> cost, bool isDarkMode) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF2A2A2A) : Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              cost['category'],
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '₹${NumberFormat('#,##,###').format(cost['amount'])}',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              '${cost['percentage'].toStringAsFixed(1)}%',
              style: TextStyle(
                fontSize: 14,
                color: isDarkMode ? Colors.white70 : Colors.grey[600],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFieldPerformanceSection(bool isDarkMode) {
    return Card(
      elevation: isDarkMode ? 4 : 2,
      color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.agriculture,
                  color: const Color(0xFF2E7D32),
                ),
                const SizedBox(width: 8),
                Text(
                  AppLocalizations.of(context)!.fieldPerformance,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ..._fieldPerformance.map((field) => _buildFieldPerformanceCard(field, isDarkMode)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildFieldPerformanceCard(Map<String, dynamic> field, bool isDarkMode) {
    final status = field['status'] as String;
    Color statusColor;
    
    switch (status) {
      case 'Excellent':
        statusColor = Colors.green;
        break;
      case 'Good':
        statusColor = Colors.blue;
        break;
      case 'Average':
        statusColor = Colors.orange;
        break;
      default:
        statusColor = Colors.red;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF2A2A2A) : Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      field['field'],
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDarkMode ? Colors.white : Colors.black87,
                      ),
                    ),
                    Text(
                      field['crop'],
                      style: TextStyle(
                        fontSize: 14,
                        color: isDarkMode ? Colors.white70 : Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    fontSize: 12,
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildFieldStat(AppLocalizations.of(context)!.area, '${field['area']} ha', Icons.landscape),
              const SizedBox(width: 16),
              _buildFieldStat(AppLocalizations.of(context)!.yield, '${field['yield']} t', Icons.trending_up),
              const SizedBox(width: 16),
              _buildFieldStat('ROI', '${field['roi']}%', Icons.account_balance_wallet),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${AppLocalizations.of(context)!.revenue}: ₹${NumberFormat('#,##,###').format(field['revenue'])}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  '${AppLocalizations.of(context)!.profit}: ₹${NumberFormat('#,##,###').format(field['profit'])}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.blue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFieldStat(String label, String value, IconData icon) {
    return Expanded(
      child: Row(
        children: [
          Icon(
            icon,
            size: 16,
            color: Colors.grey[600],
          ),
          const SizedBox(width: 4),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildROIAnalysisSection(bool isDarkMode) {
    return Card(
      elevation: isDarkMode ? 4 : 2,
      color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.account_balance_wallet,
                  color: const Color(0xFF2E7D32),
                ),
                const SizedBox(width: 8),
                Text(
                  AppLocalizations.of(context)!.roiAnalysis,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildROICard(AppLocalizations.of(context)!.overallRoi, '47.1%', Colors.green, isDarkMode),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildROICard(AppLocalizations.of(context)!.bestField, '51.1%', Colors.blue, isDarkMode),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildROICard(AppLocalizations.of(context)!.avgCostPerHa, '₹11,111', Colors.orange, isDarkMode),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildROICard(AppLocalizations.of(context)!.profitPerHa, '₹5,235', Colors.purple, isDarkMode),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildROICard(String title, String value, Color color, bool isDarkMode) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: isDarkMode ? Colors.white70 : Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildTrendsSection(bool isDarkMode) {
    return Card(
      elevation: isDarkMode ? 4 : 2,
      color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.trending_up,
                  color: const Color(0xFF2E7D32),
                ),
                const SizedBox(width: 8),
                Text(
                  AppLocalizations.of(context)!.keyTrends,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildTrendItem(AppLocalizations.of(context)!.yieldPerHectareIncreased, Colors.green, isDarkMode),
            _buildTrendItem(AppLocalizations.of(context)!.fertilizerCostsReduced, Colors.blue, isDarkMode),
            _buildTrendItem(AppLocalizations.of(context)!.waterUsageOptimized, Colors.orange, isDarkMode),
            _buildTrendItem(AppLocalizations.of(context)!.laborEfficiencyImproved, Colors.purple, isDarkMode),
          ],
        ),
      ),
    );
  }

  Widget _buildTrendItem(String text, Color color, bool isDarkMode) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            Icons.trending_up,
            color: color,
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _exportReport() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.exportReport),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
              title: Text(AppLocalizations.of(context)!.exportAsPdf),
              onTap: () {
                Navigator.pop(context);
                _exportAsPDF();
              },
            ),
            ListTile(
              leading: const Icon(Icons.table_chart, color: Colors.green),
              title: Text(AppLocalizations.of(context)!.exportAsExcel),
              onTap: () {
                Navigator.pop(context);
                _exportAsExcel();
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
        ],
      ),
    );
  }

  void _shareReport() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.sharingAnalyticsReport)),
    );
  }

  void _exportAsPDF() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.generatingPdfReport)),
    );
  }

  void _exportAsExcel() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.generatingExcelReport)),
    );
  }
}
