import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:precision_agri_farm/l10n/app_localizations.dart';
import '../../../../core/providers/theme_provider.dart';

class ThemeSwitcherWidget extends StatelessWidget {
  const ThemeSwitcherWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            leading: Icon(
              themeProvider.isDarkModeActive(context) 
                  ? Icons.dark_mode 
                  : Icons.light_mode,
              color: theme.colorScheme.primary,
            ),
            title: Text(l10n?.theme ?? 'Theme'),
            subtitle: Text(themeProvider.getCurrentThemeModeString()),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () => _showThemeDialog(context, themeProvider),
          ),
        );
      },
    );
  }

  void _showThemeDialog(BuildContext context, ThemeProvider themeProvider) {
    final l10n = AppLocalizations.of(context);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n?.theme ?? 'Theme'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: Row(
                children: [
                  const Icon(Icons.light_mode),
                  const SizedBox(width: 8),
                  Text(l10n?.lightTheme ?? 'Light Theme'),
                ],
              ),
              value: 'Light',
              groupValue: themeProvider.getCurrentThemeModeString(),
              onChanged: (value) {
                if (value != null) {
                  themeProvider.setThemeMode(value);
                  Navigator.of(context).pop();
                }
              },
            ),
            RadioListTile<String>(
              title: Row(
                children: [
                  const Icon(Icons.dark_mode),
                  const SizedBox(width: 8),
                  Text(l10n?.darkTheme ?? 'Dark Theme'),
                ],
              ),
              value: 'Dark',
              groupValue: themeProvider.getCurrentThemeModeString(),
              onChanged: (value) {
                if (value != null) {
                  themeProvider.setThemeMode(value);
                  Navigator.of(context).pop();
                }
              },
            ),
            RadioListTile<String>(
              title: Row(
                children: [
                  const Icon(Icons.settings_system_daydream),
                  const SizedBox(width: 8),
                  Text(l10n?.systemTheme ?? 'System Default'),
                ],
              ),
              value: 'System',
              groupValue: themeProvider.getCurrentThemeModeString(),
              onChanged: (value) {
                if (value != null) {
                  themeProvider.setThemeMode(value);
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