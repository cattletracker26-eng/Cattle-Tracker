import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../theme/app_colors.dart';
import 'cattle_detail_screen.dart';

/// Cattle list screen with Firestore integration and Prototype UI
class CattleListScreen extends StatefulWidget {
  const CattleListScreen({super.key});

  @override
  State<CattleListScreen> createState() => _CattleListScreenState();
}

class _CattleListScreenState extends State<CattleListScreen> {
  final _authService = AuthService();
  final _firestoreService = FirestoreService();
  String _userRole = 'staff';
  bool _isAdmin = false;
  String _selectedFilter = 'All'; // 'All', 'Male', 'Female'

  @override
  void initState() {
    super.initState();
    _fetchUserRole();
  }

  Future<void> _fetchUserRole() async {
    final user = _authService.currentUser;
    if (user != null) {
      final profile = await _authService.getUserProfile(user.uid);
      if (mounted) {
        setState(() {
          _userRole = profile?['role'] ?? 'staff';
          _isAdmin = _userRole.toLowerCase() == 'admin';
        });
      }
    }
  }

  void _showAddCattleDialog() {
    final nameController = TextEditingController();
    final ageController = TextEditingController();
    final sexController = TextEditingController();
    final tagController = TextEditingController();
    String? imageBase64;
    Uint8List? imageBytes;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          Future<void> pickImage() async {
            final picker = ImagePicker();
            final image = await picker.pickImage(
              source: ImageSource.gallery,
              maxWidth: 400,
              maxHeight: 400,
              imageQuality: 70,
            );

            if (image != null) {
              final bytes = await image.readAsBytes();
              setModalState(() {
                imageBytes = bytes;
                imageBase64 = base64Encode(bytes);
              });
            }
          }

          return Container(
            height: MediaQuery.of(context).size.height * 0.85,
            decoration: const BoxDecoration(
              color: AppColors.cream,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(30),
                topRight: Radius.circular(30),
              ),
            ),
            padding: const EdgeInsets.all(24),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const Text(
                    'Add New Cattle',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkGreen,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Prototype 3: Add Photo
                  GestureDetector(
                    onTap: pickImage,
                    child: Container(
                      width: 150,
                      height: 150,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        shape: BoxShape.circle,
                        image: imageBytes != null
                            ? DecorationImage(
                                image: MemoryImage(imageBytes!),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: imageBytes == null
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.add_circle_outline,
                                  size: 40,
                                  color: Colors.green.shade800,
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Add Photo',
                                  style: TextStyle(
                                    color: AppColors.darkGreen,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            )
                          : null,
                    ),
                  ),

                  const SizedBox(height: 32),

                  _buildDialogField('Name:', 'Input here...', nameController),
                  const SizedBox(height: 16),
                  _buildDialogField('Age:', 'Input here...', ageController),
                  const SizedBox(height: 16),
                  _buildDialogField('Sex:', 'Input here...', sexController),
                  const SizedBox(height: 16),
                  _buildDialogField('Tag ID:', 'Input here...', tagController),

                  const SizedBox(height: 40),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (nameController.text.isNotEmpty &&
                            tagController.text.isNotEmpty) {
                          final userId = _authService.currentUser?.uid;
                          if (userId != null) {
                            await _firestoreService.addCattle(
                              ownerId: userId,
                              name: nameController.text.trim(),
                              tagId: tagController.text.trim(),
                              age: ageController.text.trim(),
                              sex: sexController.text.trim(),
                              imageBase64: imageBase64,
                              latitude: 7.864915252064388,
                              longitude: 125.05414031677662,
                            );
                          }
                          if (mounted) Navigator.pop(context);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade800,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Save',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  // Padding for keyboard
                  SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDialogField(
    String label,
    String hint,
    TextEditingController controller,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: AppColors.darkText,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey.shade400),
            filled: true,
            fillColor: Colors.grey.shade200,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final userId = _authService.currentUser?.uid;

    return Scaffold(
      backgroundColor: const Color(
        0xFFD3D3D3,
      ), // Grey background from prototype
      body: Column(
        children: [
          // Header - Prototype styling
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            color: AppColors.darkGreen,
            width: double.infinity,
            child: const SafeArea(
              bottom: false,
              child: Text(
                'List',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          // Cattle list
          Expanded(
            child: userId == null
                ? const Center(child: Text('Please log in'))
                : StreamBuilder<QuerySnapshot>(
                    stream: _firestoreService.getCattleStream(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24.0),
                            child: Text(
                              'Permission Error: Make sure your Firestore Security Rules are updated.\n\nDetails: ${snapshot.error}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.red),
                            ),
                          ),
                        );
                      }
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
                                Icons.pets,
                                size: 64,
                                color: Colors.grey.shade400,
                              ),
                              const SizedBox(height: 16),
                              const Text('No cattle registered yet'),
                            ],
                          ),
                        );
                      }

                      final cattleDocs = snapshot.data!.docs;

                      // Calculate Statistics
                      final totalCattle = cattleDocs.length;
                      final maleCount = cattleDocs
                          .where(
                            (doc) =>
                                (doc.data() as Map<String, dynamic>)['sex']
                                    ?.toString()
                                    .toLowerCase() ==
                                'male',
                          )
                          .length;
                      final femaleCount = cattleDocs
                          .where(
                            (doc) =>
                                (doc.data() as Map<String, dynamic>)['sex']
                                    ?.toString()
                                    .toLowerCase() ==
                                'female',
                          )
                          .length;

                      // Apply Filter
                      final filteredDocs = cattleDocs.where((doc) {
                        if (_selectedFilter == 'All') return true;
                        final sex = (doc.data() as Map<String, dynamic>)['sex']
                            ?.toString()
                            .toLowerCase();
                        return sex == _selectedFilter.toLowerCase();
                      }).toList();

                      return Column(
                        children: [
                          // Statistics / Filter Chips
                          Container(
                            height: 60,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              children: [
                                _buildFilterChip('All', totalCattle),
                                _buildFilterChip('Male', maleCount),
                                _buildFilterChip('Female', femaleCount),
                              ],
                            ),
                          ),
                          Expanded(
                            child: filteredDocs.isEmpty
                                ? Center(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.search_off,
                                          size: 64,
                                          color: Colors.grey.shade400,
                                        ),
                                        const SizedBox(height: 16),
                                        Text(
                                          'No $_selectedFilter cattle found',
                                          style: TextStyle(
                                            color: Colors.grey.shade600,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : ListView.builder(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 10,
                                    ),
                                    itemCount: filteredDocs.length,
                                    itemBuilder: (context, index) {
                                      final doc = filteredDocs[index];
                                      final data =
                                          doc.data() as Map<String, dynamic>;
                                      final name = data['name'] ?? 'Unknown';
                                      final age = data['age'] ?? 'Unknown';
                                      final sex = data['sex'] ?? 'Unknown';
                                      final imageBase64 =
                                          data['image'] as String?;

                                      final card = GestureDetector(
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  CattleDetailScreen(
                                                    cattleId: doc.id,
                                                  ),
                                            ),
                                          );
                                        },
                                        child: _buildCattleCard(
                                          name,
                                          age,
                                          sex,
                                          imageBase64,
                                        ),
                                      );

                                      if (!_isAdmin) return card;

                                      return Dismissible(
                                        key: Key(doc.id),
                                        background: Container(
                                          color: Colors.red,
                                          alignment: Alignment.centerRight,
                                          padding: const EdgeInsets.only(
                                            right: 20,
                                          ),
                                          child: const Icon(
                                            Icons.delete,
                                            color: Colors.white,
                                          ),
                                        ),
                                        direction: DismissDirection.endToStart,
                                        onDismissed: (_) => _firestoreService
                                            .deleteCattle(doc.id, userId),
                                        child: card,
                                      );
                                    },
                                  ),
                          ),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: _isAdmin
          ? FloatingActionButton(
              onPressed: _showAddCattleDialog,
              backgroundColor: AppColors.darkGreen,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
    );
  }

  Widget _buildCattleCard(
    String name,
    String age,
    String sex,
    String? imageBase64,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Cattle Image (Base64)
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.grey.shade100,
            ),
            child: imageBase64 != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.memory(
                      base64Decode(imageBase64),
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.broken_image_outlined,
                        color: Colors.red,
                        size: 40,
                      ),
                    ),
                  )
                : const Icon(Icons.pets, color: AppColors.darkGreen, size: 40),
          ),
          const SizedBox(width: 20),

          // Info (Prototype 1 layout)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoRow('NAME:', name),
                const SizedBox(height: 6),
                _buildInfoRow('Age:', '$age Year Old'),
                const SizedBox(height: 4),
                _buildInfoRow('Sex:', sex),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(color: Colors.black, fontSize: 14),
        children: [
          TextSpan(
            text: '$label ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          TextSpan(text: value),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, int count) {
    final isSelected = _selectedFilter == label;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text('$label ($count)'),
        selected: isSelected,
        onSelected: (bool value) {
          setState(() {
            _selectedFilter = label;
          });
        },
        selectedColor: AppColors.darkGreen.withOpacity(0.2),
        checkmarkColor: AppColors.darkGreen,
        labelStyle: TextStyle(
          color: isSelected ? AppColors.darkGreen : Colors.black87,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isSelected ? AppColors.darkGreen : Colors.grey.shade300,
          ),
        ),
      ),
    );
  }
}
