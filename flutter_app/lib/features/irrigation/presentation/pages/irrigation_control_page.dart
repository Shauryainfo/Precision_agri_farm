import 'package:flutter/material.dart';
import 'package:precision_agri_farm/generated/app_localizations.dart';
import '../../../../core/utils/localization_helper.dart';

class IrrigationControlPage extends StatefulWidget {
  const IrrigationControlPage({super.key});

  @override
  State<IrrigationControlPage> createState() => _IrrigationControlPageState();
}

class _IrrigationControlPageState extends State<IrrigationControlPage> {
  bool _isIrrigating = false;
  final List<String> _log = [];
  final TextEditingController _moreController = TextEditingController();

  void _toggleIrrigation() {
    showDialog(
      context: context,
      builder: (context) {
        final moreController = TextEditingController();
        return AlertDialog(
          title: Text(_isIrrigating ? 'Stop Irrigation' : 'Start Irrigation'),
          content: TextField(
            controller: moreController,
            decoration: const InputDecoration(labelText: 'More Info'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(context.l10n?.cancel ?? 'Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _isIrrigating = !_isIrrigating;
                  _log.insert(0, '${_isIrrigating ? 'Started' : 'Stopped'} irrigation at ${DateTime.now().toString().substring(0, 16)}'
                    + (moreController.text.isNotEmpty ? '\nMore: ${moreController.text}' : ''));
                });
                Navigator.pop(context);
              },
              child: Text(_isIrrigating ? 'Stop' : 'Start'),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _moreController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
                 title: Text(l10n?.irrigationControl ?? 'Irrigation Control'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _isIrrigating ? 'Irrigation is ON' : 'Irrigation is OFF',
                    style: TextStyle(
                      color: _isIrrigating ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
                Switch(
                  value: _isIrrigating,
                  onChanged: (v) => _toggleIrrigation(),
                  activeColor: Colors.green,
                ),
              ],
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              icon: Icon(_isIrrigating ? Icons.stop : Icons.play_arrow),
              label: Text(_isIrrigating ? 'Stop Irrigation' : 'Start Irrigation'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _isIrrigating ? Colors.red : Colors.green,
                foregroundColor: Colors.white,
              ),
              onPressed: _toggleIrrigation,
            ),
            const SizedBox(height: 24),
                         Text(l10n?.irrigationLog ?? 'Irrigation Log', style: const TextStyle(fontWeight: FontWeight.bold)),
            Expanded(
              child: _log.isEmpty
                                     ? Center(child: Text(l10n?.noIrrigationActivity ?? 'No irrigation activity'))
                  : ListView.builder(
                      itemCount: _log.length,
                      itemBuilder: (context, i) => ListTile(
                        leading: Icon(_log[i].startsWith('Started') ? Icons.play_arrow : Icons.stop, color: _log[i].startsWith('Started') ? Colors.green : Colors.red),
                        title: Text(_log[i]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
