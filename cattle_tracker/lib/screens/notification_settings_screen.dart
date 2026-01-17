import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  bool _pushNotifications = true;
  bool _geofenceAlerts = true;
  bool _activityUpdates = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFC8D1C3).withOpacity(0.5),
      appBar: AppBar(
        title: const Text(
          'Notifications',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.darkGreen,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildSwitchTile(
            'Push Notifications',
            'General app notifications',
            _pushNotifications,
            (v) => setState(() => _pushNotifications = v),
          ),
          const SizedBox(height: 16),
          _buildSwitchTile(
            'Geofence Alerts',
            'Notify when cattle leave the safe zone',
            _geofenceAlerts,
            (v) => setState(() => _geofenceAlerts = v),
          ),
          const SizedBox(height: 16),
          _buildSwitchTile(
            'Activity Updates',
            'Notify on every animal check-in',
            _activityUpdates,
            (v) => setState(() => _activityUpdates = v),
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchTile(
    String title,
    String subtitle,
    bool value,
    Function(bool) onChanged,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: SwitchListTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        value: value,
        onChanged: onChanged,
        activeColor: AppColors.darkGreen,
      ),
    );
  }
}
