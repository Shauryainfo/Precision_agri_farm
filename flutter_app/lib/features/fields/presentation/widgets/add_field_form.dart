import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/theme_provider.dart';
import '../../../../core/services/field_mapping_service.dart';
import '../../../../core/services/weather_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../generated/app_localizations.dart';

class AddFieldForm extends StatefulWidget {
  final VoidCallback? onFieldAdded;

  const AddFieldForm({
    super.key,
    this.onFieldAdded,
  });

  @override
  State<AddFieldForm> createState() => _AddFieldFormState();
}

class _AddFieldFormState extends State<AddFieldForm> {
  final _formKey = GlobalKey<FormState>();
  final FieldMappingService _fieldMappingService = FieldMappingService();
  final WeatherService _weatherService = WeatherService();

  // Form fields
  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _areaController = TextEditingController();
  final _soilPhController = TextEditingController();
  final _notesController = TextEditingController();

  String _selectedCropType = '';
  String _selectedCropVariety = 'HD 2967';
  String _selectedSoilType = '';
  String _selectedAreaUnit = '';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {
        _selectedAreaUnit = AppLocalizations.of(context)!.hectares;
        _selectedSoilType = AppLocalizations.of(context)!.loamy;
        _selectedCropType = AppLocalizations.of(context)!.wheat;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.addNewField),
        backgroundColor: AppTheme.primaryColor,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
              key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildTextField(
              controller: _nameController,
                      label: AppLocalizations.of(context)!.fieldName,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return AppLocalizations.of(context)!.pleaseEnterFieldName;
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
                    _buildTextField(
              controller: _locationController,
                      label: AppLocalizations.of(context)!.location,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return AppLocalizations.of(context)!.enterLocation;
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
                    _buildTextField(
                    controller: _areaController,
                      label: AppLocalizations.of(context)!.area,
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return AppLocalizations.of(context)!.pleaseEnterArea;
                      }
                      if (double.tryParse(value) == null) {
                          return AppLocalizations.of(context)!.pleaseEnterValidNumber;
                      }
                      return null;
                    },
                  ),
                    const SizedBox(height: 16),
                    _buildDropdown(
                    value: _selectedAreaUnit,
                      items: [
                        AppLocalizations.of(context)!.hectares,
                        AppLocalizations.of(context)!.acres,
                        AppLocalizations.of(context)!.squareMeters
                      ],
                      label: AppLocalizations.of(context)!.areaUnit,
                    onChanged: (value) {
                      setState(() {
                        _selectedAreaUnit = value!;
                      });
                    },
            ),
            const SizedBox(height: 16),
                    _buildDropdown(
              value: _selectedSoilType,
                      items: [
                        AppLocalizations.of(context)!.loamy,
                        AppLocalizations.of(context)!.clay,
                        AppLocalizations.of(context)!.sandy,
                        AppLocalizations.of(context)!.silt
                      ],
                      label: AppLocalizations.of(context)!.soilType,
              onChanged: (value) {
                setState(() {
                  _selectedSoilType = value!;
                });
              },
            ),
            const SizedBox(height: 16),
                    _buildTextField(
              controller: _soilPhController,
                      label: AppLocalizations.of(context)!.soilPh,
              keyboardType: TextInputType.number,
              validator: (value) {
                        if (value != null && value.isNotEmpty) {
                final ph = double.tryParse(value);
                if (ph == null || ph < 0 || ph > 14) {
                            return AppLocalizations.of(context)!.phMustBeBetween0And14;
                          }
                }
                return null;
              },
            ),
                    const SizedBox(height: 16),
                    _buildDropdown(
                      value: _selectedCropType,
                      items: [
                        AppLocalizations.of(context)!.wheat,
                        AppLocalizations.of(context)!.rice,
                        AppLocalizations.of(context)!.corn,
                        AppLocalizations.of(context)!.soybeans,
                        AppLocalizations.of(context)!.cotton
                      ],
                      label: AppLocalizations.of(context)!.cropType,
                      onChanged: (value) {
                        setState(() {
                          _selectedCropType = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _notesController,
                      label: AppLocalizations.of(context)!.notes,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _submitForm,
            style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
                      child: Text(
                        AppLocalizations.of(context)!.addField,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
              decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        filled: true,
        fillColor: Colors.grey[50],
      ),
    );
  }

  Widget _buildDropdown({
    required String value,
    required List<String> items,
    required String label,
    required void Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      items: items.map((String item) {
        return DropdownMenuItem<String>(
          value: item,
          child: Text(item),
                );
              }).toList(),
      onChanged: onChanged,
              decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        filled: true,
        fillColor: Colors.grey[50],
      ),
    );
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
    setState(() {
      _isLoading = true;
    });

    try {
      // Create field data
      final fieldData = {
        'name': _nameController.text,
        'location': _locationController.text,
          'area': double.parse(_areaController.text),
        'areaUnit': _selectedAreaUnit,
          'soilType': _selectedSoilType,
          'soilPh': _soilPhController.text.isNotEmpty 
              ? double.parse(_soilPhController.text) 
              : null,
        'cropType': _selectedCropType,
        'cropVariety': _selectedCropVariety,
        'notes': _notesController.text,
          'createdAt': DateTime.now().toIso8601String(),
        'status': 'Active',
        };

        // In a real app, you would save this to Firebase
        print('Field data: $fieldData');
        
        // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.fieldAddedSuccessfully),
            backgroundColor: Colors.green,
          ),
        );
        
          // Call callback if provided
        widget.onFieldAdded?.call();
          
          // Navigate back
          Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(AppLocalizations.of(context)!.errorAddingField(e.toString())),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
        if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _areaController.dispose();
    _soilPhController.dispose();
    _notesController.dispose();
    super.dispose();
  }
} 