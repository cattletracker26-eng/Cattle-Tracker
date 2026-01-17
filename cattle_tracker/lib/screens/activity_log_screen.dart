import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../theme/app_colors.dart';

/// Activity log screen showing user activity history
class ActivityLogScreen extends StatelessWidget {
  const ActivityLogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();
    final firestoreService = FirestoreService();
    final userId = authService.currentUser?.uid;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: const Text('Activity Logs'),
        backgroundColor: AppColors.darkGreen,
        foregroundColor: AppColors.white,
      ),
      body: userId == null
          ? const Center(child: Text('Please log in'))
          : StreamBuilder<QuerySnapshot>(
              stream: firestoreService.getActivityLogsStream(userId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.darkGreen,
                    ),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.history,
                          size: 64,
                          color: AppColors.darkGreen.withOpacity(0.3),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No activity yet',
                          style: TextStyle(
                            color: AppColors.darkText.withOpacity(0.5),
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                final logs = snapshot.data!.docs;

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: logs.length,
                  itemBuilder: (context, index) {
                    final doc = logs[index];
                    final data = doc.data() as Map<String, dynamic>;
                    final action = data['action'] ?? 'unknown';
                    final description = data['description'] ?? '';
                    final timestamp = data['timestamp'] as Timestamp?;
                    final timeStr = timestamp != null
                        ? _formatTimestamp(timestamp.toDate())
                        : 'Unknown time';

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          // Icon based on action type
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: _getActionColor(action).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              _getActionIcon(action),
                              color: _getActionColor(action),
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 16),

                          // Log info
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _formatActionTitle(action),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.darkText,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  description,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppColors.darkText.withOpacity(0.6),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Time
                          Text(
                            timeStr,
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.darkText.withOpacity(0.4),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
    );
  }

  IconData _getActionIcon(String action) {
    switch (action) {
      case 'login':
        return Icons.login;
      case 'logout':
        return Icons.logout;
      case 'signup':
        return Icons.person_add;
      case 'cattle_added':
        return Icons.add_circle;
      case 'cattle_deleted':
        return Icons.remove_circle;
      case 'geofence_breach':
        return Icons.warning;
      case 'geofence_updated':
        return Icons.location_on;
      case 'profile_update':
        return Icons.edit;
      default:
        return Icons.info;
    }
  }

  Color _getActionColor(String action) {
    switch (action) {
      case 'login':
      case 'signup':
        return AppColors.darkGreen;
      case 'logout':
        return Colors.orange;
      case 'cattle_added':
        return Colors.blue;
      case 'cattle_deleted':
        return Colors.red;
      case 'geofence_breach':
        return Colors.red;
      case 'geofence_updated':
        return Colors.purple;
      case 'profile_update':
        return Colors.teal;
      default:
        return AppColors.darkGreen;
    }
  }

  String _formatActionTitle(String action) {
    switch (action) {
      case 'login':
        return 'Login';
      case 'logout':
        return 'Logout';
      case 'signup':
        return 'Account Created';
      case 'cattle_added':
        return 'Cattle Added';
      case 'cattle_deleted':
        return 'Cattle Removed';
      case 'geofence_breach':
        return 'Geofence Alert';
      case 'geofence_updated':
        return 'Geofence Updated';
      case 'profile_update':
        return 'Profile Updated';
      default:
        return action;
    }
  }

  String _formatTimestamp(DateTime dateTime) {
    final now = DateTime.now();
    final diff = now.difference(dateTime);

    if (diff.inMinutes < 1) {
      return 'Just now';
    } else if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}d ago';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }
}
