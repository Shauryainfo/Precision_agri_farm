import 'package:flutter/material.dart';
import 'package:precision_agri_farm/generated/app_localizations.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _moreController = TextEditingController();
  final List<Map<String, String>> _reports = [];

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _moreController.dispose();
    super.dispose();
  }

  void _addReport() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _reports.insert(0, {
          'title': _titleController.text,
          'desc': _descController.text,
          'more': _moreController.text,
          'time': DateTime.now().toString(),
        });
        _titleController.clear();
        _descController.clear();
        _moreController.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
                 title: Text(l10n?.reports ?? 'Reports'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(labelText: 'Report Title'),
                    validator: (v) => v == null || v.isEmpty ? 'Enter title' : null,
                  ),
                  TextFormField(
                    controller: _descController,
                    decoration: const InputDecoration(labelText: 'Description'),
                    validator: (v) => v == null || v.isEmpty ? 'Enter description' : null,
                  ),
                  TextFormField(
                    controller: _moreController,
                    decoration: const InputDecoration(labelText: 'More Info'),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: _addReport,
                                         child: Text(l10n?.addReport ?? 'Add Report'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _reports.isEmpty
                                     ? Center(child: Text(l10n?.noReportsYet ?? 'No reports yet'))
                  : ListView.builder(
                      itemCount: _reports.length,
                      itemBuilder: (context, i) {
                        final r = _reports[i];
                        return Card(
                          child: ListTile(
                            title: Text(r['title'] ?? ''),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(r['desc'] ?? ''),
                                if ((r['more'] ?? '').isNotEmpty)
                                  Text('${l10n?.more ?? 'More'}: ${r['more']}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                              ],
                            ),
                            trailing: Text(
                              r['time']?.substring(0, 16) ?? '',
                              style: const TextStyle(fontSize: 10),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
