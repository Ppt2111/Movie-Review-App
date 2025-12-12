import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/movie_provider.dart';
import '../services/notification_service.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final NotificationService _notificationService = NotificationService();

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final movieProvider = Provider.of<MovieProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Dark Mode'),
            value: themeProvider.isDarkMode,
            onChanged: (value) {
              themeProvider.toggleTheme(value);
            },
          ),
          const Divider(),

          // Notification Settings
          SwitchListTile(
              title: const Text('Enable Notifications'),
              value: movieProvider.notificationsEnabled,
              onChanged: (value) async {
                //request permission if enabling notifications
                if (value) {
                  final hasPermission =
                      await _notificationService.requestPermission();
                  if (!hasPermission) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                              'Notification permission denied. Please enable it in settings.'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                    return;
                  }
                }
                movieProvider.setNotificationsEnabled(value);

                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(value
                          ? 'Notifications Enabled'
                          : 'Notifications Disabled'),
                      backgroundColor: value ? Colors.green : Colors.orange,
                    ),
                  );
                }
              }),

          //test notification button (debug)

          ListTile(
            leading: const Icon(Icons.bug_report),
            title: const Text('Test Notification'),
            onTap: () async {
              await _notificationService.showNewMovieNotification(
                movieTitle: 'Test Movie',
                movieId: 999,
              );

              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Test notification sent!'),
                    backgroundColor: Colors.blue,
                  ),
                );
              }
            },
          ),

          const Divider(),

          ListTile(
            title: const Text('About'),
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('About Film Review App'),
                  content: const Text(
                    'Film Review App v1.0\n\nA simple app to browse, review, and rate movies.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Close'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
