import 'package:flutter/material.dart';
import 'package:precision_agri_farm/generated/app_localizations.dart';

class FertilizerManagementPage extends StatefulWidget {
  const FertilizerManagementPage({super.key});

  @override
  State<FertilizerManagementPage> createState() => _FertilizerManagementPageState();
}

class _FertilizerManagementPageState extends State<FertilizerManagementPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _moreController = TextEditingController();
  final List<Map<String, String>> _fertilizers = [];

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _moreController.dispose();
    super.dispose();
  }

  void _addFertilizer() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _fertilizers.insert(0, {
          'name': _nameController.text,
          'amount': _amountController.text,
          'more': _moreController.text,
          'time': DateTime.now().toString(),
        });
        _nameController.clear();
        _amountController.clear();
        _moreController.clear();
      });
    }
  }

  void _removeFertilizer(int index) {
    setState(() {
      _fertilizers.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
             appBar: AppBar(title: Text(l10n?.fertilizerManagement ?? 'Fertilizer Management')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Fertilizer Name'),
                    validator: (v) => v == null || v.isEmpty ? 'Enter name' : null,
                  ),
                  TextFormField(
                    controller: _amountController,
                    decoration: const InputDecoration(labelText: 'Amount (kg)'),
                    keyboardType: TextInputType.number,
                    validator: (v) => v == null || v.isEmpty ? 'Enter amount' : null,
                  ),
                  TextFormField(
                    controller: _moreController,
                    decoration: const InputDecoration(labelText: 'More Info'),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: _addFertilizer,
                                         child: Text(l10n?.addFertilizer ?? 'Add Fertilizer'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _fertilizers.isEmpty
                                     ? Center(child: Text(l10n?.noFertilizerRecords ?? 'No fertilizer records yet.'))
                  : ListView.builder(
                      itemCount: _fertilizers.length,
                      itemBuilder: (context, i) {
                        final f = _fertilizers[i];
                        return Card(
                          child: ListTile(
                            title: Text(f['name'] ?? ''),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                                                 Text('${l10n?.amount ?? 'Amount'}: ${f['amount'] ?? ''} kg'),
                                if ((f['more'] ?? '').isNotEmpty)
                                                                                                                                             Text('${l10n?.more ?? 'More'}: ${f['more']}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                              ],
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  f['time']?.substring(0, 16) ?? '',
                                  style: const TextStyle(fontSize: 10),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => _removeFertilizer(i),
                                ),
                              ],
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
