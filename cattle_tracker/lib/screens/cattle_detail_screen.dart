import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../theme/app_colors.dart';

class CattleDetailScreen extends StatelessWidget {
  final String cattleId;

  const CattleDetailScreen({super.key, required this.cattleId});

  @override
  Widget build(BuildContext context) {
    final firestoreService = FirestoreService();
    final authService = AuthService();

    return FutureBuilder<Map<String, dynamic>?>(
      future: authService.getUserProfile(authService.currentUser?.uid ?? ''),
      builder: (context, userSnapshot) {
        final role = userSnapshot.data?['role'] ?? 'staff';
        final isAdmin = role.toString().toLowerCase() == 'admin';

        return StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection('cattle')
              .doc(cattleId)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                backgroundColor: Colors.white,
                body: Center(
                  child: CircularProgressIndicator(color: AppColors.darkGreen),
                ),
              );
            }

            if (!snapshot.hasData || !snapshot.data!.exists) {
              return Scaffold(
                appBar: AppBar(
                  backgroundColor: AppColors.darkGreen,
                  foregroundColor: Colors.white,
                ),
                body: const Center(
                  child: Text('Cattle not found or has been deleted.'),
                ),
              );
            }

            final cattleData = snapshot.data!.data() as Map<String, dynamic>;
            final name = cattleData['name'] ?? 'Unknown';
            final tagId = cattleData['tagId'] ?? 'N/A';
            final age = cattleData['age'] ?? 'N/A';
            final sex = cattleData['sex'] ?? 'N/A';
            final status = cattleData['status'] ?? 'Inside';
            final imageBase64 = cattleData['image'] as String?;
            final ownerId = cattleData['ownerId'] as String?;

            return Scaffold(
              backgroundColor: Colors.grey.shade100,
              appBar: AppBar(
                title: Text(
                  name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                backgroundColor: AppColors.darkGreen,
                foregroundColor: Colors.white,
                actions: [
                  if (isAdmin)
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _showDeleteConfirmation(
                        context,
                        firestoreService,
                        name,
                        ownerId,
                      ),
                    ),
                ],
              ),
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    // Top Image
                    Container(
                      height: 250,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        image: imageBase64 != null
                            ? DecorationImage(
                                image: MemoryImage(base64Decode(imageBase64)),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: imageBase64 == null
                          ? const Icon(
                              Icons.pets,
                              size: 100,
                              color: Colors.grey,
                            )
                          : null,
                    ),

                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Info Card
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                _buildDetailRow('Tag ID', tagId),
                                const Divider(height: 30),
                                _buildDetailRow('Age', '$age Years Old'),
                                const Divider(height: 30),
                                _buildDetailRow('Sex', sex),
                                const Divider(height: 30),
                                _buildDetailRow(
                                  'Status',
                                  status,
                                  valueColor: status == 'Inside'
                                      ? Colors.green
                                      : Colors.red,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 30),

                          // Recent Activity Title
                          const Text(
                            'Recent Activity Log',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.darkGreen,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Logs Stream
                          StreamBuilder<QuerySnapshot>(
                            stream: firestoreService.getCattleLogsStream(
                              cattleId,
                              limit: 10,
                            ),
                            builder: (context, logSnapshot) {
                              if (logSnapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return const Center(
                                  child: Padding(
                                    padding: EdgeInsets.all(20.0),
                                    child: CircularProgressIndicator(),
                                  ),
                                );
                              }

                              if (!logSnapshot.hasData ||
                                  logSnapshot.data!.docs.isEmpty) {
                                return const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 20),
                                  child: Text(
                                    'No activity logs found for this animal.',
                                  ),
                                );
                              }

                              final logs = logSnapshot.data!.docs;

                              return ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: logs.length,
                                itemBuilder: (context, index) {
                                  final log =
                                      logs[index].data()
                                          as Map<String, dynamic>;
                                  final description = log['description'] ?? '';
                                  final timestamp =
                                      log['timestamp'] as Timestamp?;
                                  final dateStr = timestamp != null
                                      ? _formatTimestamp(timestamp.toDate())
                                      : '';

                                  return ListTile(
                                    leading: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: AppColors.darkGreen.withOpacity(
                                          0.1,
                                        ),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.history,
                                        size: 20,
                                        color: AppColors.darkGreen,
                                      ),
                                    ),
                                    title: Text(
                                      description,
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                    subtitle: Text(
                                      dateStr,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    contentPadding: EdgeInsets.zero,
                                  );
                                },
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? Colors.black87,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  void _showDeleteConfirmation(
    BuildContext context,
    FirestoreService firestoreService,
    String name,
    String? ownerId,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Cattle'),
        content: Text(
          'Are you sure you want to delete $name? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (ownerId != null) {
                await firestoreService.deleteCattle(cattleId, ownerId);
                if (context.mounted) {
                  Navigator.pop(context); // Close dialog
                  Navigator.pop(context); // Go back to list
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
