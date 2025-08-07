import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:precision_agri_farm/generated/app_localizations.dart';
import '../../../../core/providers/language_provider.dart';

class LanguageSwitcherWidget extends StatelessWidget {
  const LanguageSwitcherWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    
    return Consumer<LanguageProvider>(
      builder: (context, languageProvider, child) {
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            leading: Icon(
              Icons.language,
              color: theme.colorScheme.primary,
            ),
            title: Text(l10n?.language ?? 'Language'),
            subtitle: Text(languageProvider.getLocalizedLanguageName(context)),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () => _showLanguageDialog(context, languageProvider),
          ),
        );
      },
    );
  }

  void _showLanguageDialog(BuildContext context, LanguageProvider languageProvider) {
    final l10n = AppLocalizations.of(context);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n?.language ?? 'Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: Text(l10n?.english ?? 'English'),
              value: 'en',
              groupValue: languageProvider.getCurrentLanguageCode(),
              onChanged: (value) {
                if (value != null) {
                  languageProvider.setLanguage(value);
                  Navigator.of(context).pop();
                }
              },
            ),
            RadioListTile<String>(
              title: Text(l10n?.hindi ?? 'Hindi'),
              value: 'hi',
              groupValue: languageProvider.getCurrentLanguageCode(),
              onChanged: (value) {
                if (value != null) {
                  languageProvider.setLanguage(value);
                  Navigator.of(context).pop();
                }
              },
            ),
            RadioListTile<String>(
              title: Text(l10n?.marathi ?? 'Marathi'),
              value: 'mr',
              groupValue: languageProvider.getCurrentLanguageCode(),
              onChanged: (value) {
                if (value != null) {
                  languageProvider.setLanguage(value);
                  Navigator.of(context).pop();
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n?.cancel ?? 'Cancel'),
          ),
        ],
      ),
    );
  }
} 