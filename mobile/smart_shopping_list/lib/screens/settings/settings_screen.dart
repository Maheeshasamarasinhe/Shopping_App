import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smart_shopping_list/providers/user_provider.dart';
import 'package:smart_shopping_list/utils/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          // Appearance Section
          _sectionHeader('Appearance'),
          _settingsTile(
            icon: Icons.dark_mode,
            title: 'Theme',
            subtitle: _getThemeName(userProvider.themeMode),
            onTap: () => _showThemeSelector(context, userProvider),
          ),
          _settingsTile(
            icon: Icons.language,
            title: 'Language',
            subtitle: 'English',
            onTap: () {
              // TODO: Language selection
            },
          ),
          const Divider(),

          // Notifications Section
          _sectionHeader('Notifications'),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_outlined),
            title: const Text('Push Notifications'),
            subtitle: const Text('Receive reminders and updates'),
            value: userProvider.notificationsEnabled,
            onChanged: (value) {
              userProvider.setNotificationsEnabled(value);
            },
          ),
          SwitchListTile(
            secondary: const Icon(Icons.location_on_outlined),
            title: const Text('Location Reminders'),
            subtitle: const Text('Get notified when near stores'),
            value: userProvider.locationRemindersEnabled,
            onChanged: (value) {
              userProvider.setLocationRemindersEnabled(value);
            },
          ),
          SwitchListTile(
            secondary: const Icon(Icons.attach_money),
            title: const Text('Budget Alerts'),
            subtitle: const Text('Get alerts when approaching budget limit'),
            value: userProvider.budgetAlertsEnabled,
            onChanged: (value) {
              userProvider.setBudgetAlertsEnabled(value);
            },
          ),
          const Divider(),

          // Shopping Preferences Section
          _sectionHeader('Shopping Preferences'),
          _settingsTile(
            icon: Icons.monetization_on,
            title: 'Currency',
            subtitle: userProvider.currency,
            onTap: () => _showCurrencySelector(context, userProvider),
          ),
          _settingsTile(
            icon: Icons.sort,
            title: 'Default Sort Order',
            subtitle: 'Date Added',
            onTap: () {
              // TODO: Sort order selection
            },
          ),
          SwitchListTile(
            secondary: const Icon(Icons.volume_up_outlined),
            title: const Text('Scan Sound'),
            subtitle: const Text('Play sound when barcode is scanned'),
            value: true,
            onChanged: (value) {
              // TODO: Save scan sound preference
            },
          ),
          const Divider(),

          // Data & Privacy Section
          _sectionHeader('Data & Privacy'),
          _settingsTile(
            icon: Icons.download,
            title: 'Export Data',
            subtitle: 'Download your shopping data',
            onTap: () {
              // TODO: Export data
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Exporting data...')),
              );
            },
          ),
          _settingsTile(
            icon: Icons.upload,
            title: 'Import Data',
            subtitle: 'Import shopping data from file',
            onTap: () {
              // TODO: Import data
            },
          ),
          _settingsTile(
            icon: Icons.delete_sweep,
            title: 'Clear Cache',
            subtitle: 'Free up storage space',
            onTap: () {
              _confirmClearCache(context);
            },
          ),
          _settingsTile(
            icon: Icons.security,
            title: 'Privacy Policy',
            onTap: () {
              // TODO: Show privacy policy
            },
          ),
          const Divider(),

          // About Section
          _sectionHeader('About'),
          _settingsTile(
            icon: Icons.info_outline,
            title: 'Version',
            subtitle: '1.0.0',
            onTap: () {},
          ),
          _settingsTile(
            icon: Icons.description_outlined,
            title: 'Terms of Service',
            onTap: () {
              // TODO: Show terms
            },
          ),
          _settingsTile(
            icon: Icons.code,
            title: 'Open Source Licenses',
            onTap: () {
              showLicensePage(
                context: context,
                applicationName: 'Smart Shopping List',
                applicationVersion: '1.0.0',
              );
            },
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppTheme.primaryColor,
        ),
      ),
    );
  }

  Widget _settingsTile({
    required IconData icon,
    required String title,
    String? subtitle,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey[600]),
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle) : null,
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  String _getThemeName(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
      case ThemeMode.system:
        return 'System';
    }
  }

  void _showThemeSelector(BuildContext context, UserProvider userProvider) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Choose Theme',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              RadioListTile<ThemeMode>(
                title: const Text('Light'),
                value: ThemeMode.light,
                groupValue: userProvider.themeMode,
                onChanged: (value) {
                  userProvider.setThemeMode(value!);
                  Navigator.pop(context);
                },
              ),
              RadioListTile<ThemeMode>(
                title: const Text('Dark'),
                value: ThemeMode.dark,
                groupValue: userProvider.themeMode,
                onChanged: (value) {
                  userProvider.setThemeMode(value!);
                  Navigator.pop(context);
                },
              ),
              RadioListTile<ThemeMode>(
                title: const Text('System Default'),
                value: ThemeMode.system,
                groupValue: userProvider.themeMode,
                onChanged: (value) {
                  userProvider.setThemeMode(value!);
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showCurrencySelector(BuildContext context, UserProvider userProvider) {
    final currencies = ['USD', 'EUR', 'GBP', 'LKR', 'INR', 'JPY', 'CNY', 'AUD'];

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Choose Currency',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              ...currencies.map((currency) {
                return RadioListTile<String>(
                  title: Text(currency),
                  value: currency,
                  groupValue: userProvider.currency,
                  onChanged: (value) {
                    userProvider.setCurrency(value!);
                    Navigator.pop(context);
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  void _confirmClearCache(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Cache'),
        content: const Text(
          'This will clear all cached data. Your shopping lists and settings will be preserved.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Cache cleared!')),
              );
            },
            style: TextButton.styleFrom(foregroundColor: AppTheme.errorColor),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}
