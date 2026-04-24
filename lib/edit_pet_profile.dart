import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EditPetProfileScreen extends StatefulWidget {
  final String petId;
  final Map<String, dynamic> data;

  const EditPetProfileScreen({
    super.key,
    required this.petId,
    required this.data,
  });

  @override
  State<EditPetProfileScreen> createState() => _EditPetProfileScreenState();
}

class _EditPetProfileScreenState extends State<EditPetProfileScreen> {
  File? _image;
  final ImagePicker _picker = ImagePicker();

  // --- CONTROLLERS (based on your UI fields) ---
  late TextEditingController ageController;
  late TextEditingController weightController;

  @override
  void initState() {
    super.initState();

    ageController = TextEditingController(
      text: widget.data['age'] ?? '',
    );

    weightController = TextEditingController(
      text: widget.data['weight'] ?? '',
    );
  }

  Future<void> _pickImage() async {
    final XFile? pickedFile =
    await _picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  // --- FIRESTORE UPDATE FUNCTION ---
  Future<void> update() async {
    final user = FirebaseAuth.instance.currentUser;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid)
        .collection('pets')
        .doc(widget.petId)
        .update({
      "age": ageController.text,
      "weight": weightController.text,
      // NOTE: image upload not included yet (can add Firebase Storage later)
    });

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        toolbarHeight: 90,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF2C2C2C)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Edit My Pet Profile',
          style: GoogleFonts.balsamiqSans(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF2C2C2C),
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(
              color: Colors.grey.withOpacity(0.2), height: 1.0),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 25),
        child: Column(
          children: [
            const SizedBox(height: 40),

            // --- PHOTO UPLOAD SECTION ---
            Center(
              child: GestureDetector(
                onTap: _pickImage,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircleAvatar(
                      radius: 70,
                      backgroundColor: const Color(0xFFE0E0E0),
                      backgroundImage: _image != null
                          ? FileImage(_image!)
                          : (widget.data['image'] != null &&
                          widget.data['image'] != '')
                          ? NetworkImage(widget.data['image'])
                          : const AssetImage(
                          'assets/lucky_pomeranian.jpg')
                      as ImageProvider,
                    ),
                    Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.camera_alt,
                          color: Colors.white70, size: 30),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            GestureDetector(
              onTap: _pickImage,
              child: const Text(
                'Change Pet Photo',
                style: TextStyle(
                  color: Color(0xFF6CCC77),
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),

            const SizedBox(height: 40),

            // --- EDIT FIELDS ---
            Row(
              children: [
                Expanded(
                  child: _buildEditField(
                    'Edit Age (Years)',
                    'Update their age',
                    ageController,
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: _buildEditField(
                    'Edit Weight (kg)',
                    'Update their age',
                    weightController,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 35),

            // --- SAVE BUTTON ---
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: update, // <-- CONNECTED TO FIREBASE
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2D3F50),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30)),
                  elevation: 0,
                ),
                child: const Text(
                  'Save My Pet Profile',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // --- UPDATED HELPER WITH CONTROLLER ---
  Widget _buildEditField(
      String label, String placeholder, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2C2C2C),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: placeholder,
            hintStyle:
            const TextStyle(color: Colors.grey, fontSize: 14),
            contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide:
              BorderSide(color: Colors.grey.withOpacity(0.4)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide:
              const BorderSide(color: Color(0xFF6CCC77)),
            ),
          ),
        ),
      ],
    );
  }
}