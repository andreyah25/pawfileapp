import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:io';

import 'home.dart';

class AddPetProfilePage extends StatefulWidget {
  const AddPetProfilePage({super.key});

  @override
  State<AddPetProfilePage> createState() => _AddPetProfilePageState();
}

class _AddPetProfilePageState extends State<AddPetProfilePage> {
  final TextEditingController name = TextEditingController();
  final TextEditingController breed = TextEditingController();
  final TextEditingController age = TextEditingController();
  final TextEditingController weight = TextEditingController();

  File? _image;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (picked != null) {
      setState(() {
        _image = File(picked.path);
      });
    }
  }

  // --- IMAGE UPLOAD ---
  Future<String> uploadImage() async {
    if (_image == null) return "";

    final user = FirebaseAuth.instance.currentUser;

    final ref = FirebaseStorage.instance
        .ref()
        .child('pets')
        .child(user!.uid)
        .child('${DateTime.now().millisecondsSinceEpoch}.jpg');

    await ref.putFile(_image!);

    return await ref.getDownloadURL();
  }

  // --- SAVE PET TO FIRESTORE ---
  Future<void> savePet() async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        debugPrint("❌ No logged in user");
        return;
      }

      debugPrint("📤 Uploading image...");
      final url = await uploadImage();

      debugPrint("📤 Saving to Firestore...");

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('pets')
          .add({
        "name": name.text.trim(),
        "breed": breed.text.trim(),
        "age": age.text.trim(),
        "weight": weight.text.trim(),
        "image": url,
        "createdAt": Timestamp.now(),
      });

      debugPrint("✅ Pet saved successfully");

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } catch (e) {
      debugPrint("❌ ERROR: $e");

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error saving pet: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            children: [
              const SizedBox(height: 40),

              Text(
                'Add Your Pet',
                style: GoogleFonts.balsamiqSans(
                  fontSize: 42,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFFFF6F62),
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                'Tell us about your furry friend',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: Colors.grey),
              ),

              const SizedBox(height: 30),

              // IMAGE PICKER
              GestureDetector(
                onTap: _pickImage,
                child: CircleAvatar(
                  radius: 70,
                  backgroundColor: const Color(0xFFE0E0E0),
                  backgroundImage:
                  _image != null ? FileImage(_image!) : null,
                  child: _image == null
                      ? const Icon(Icons.camera_alt, size: 40)
                      : null,
                ),
              ),

              const SizedBox(height: 40),

              _buildLabel("Pet Name"),
              _buildTextField(name, "Who’s this buddy?"),

              const SizedBox(height: 20),

              _buildLabel("Breed"),
              _buildTextField(breed, "Breed type"),

              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel("Age"),
                        _buildTextField(age, "Years"),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel("Weight"),
                        _buildTextField(weight, "kg"),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 40),

              // SAVE BUTTON
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: savePet,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2D3F50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text(
                    "Save My Pet Profile",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
          color: Color(0xFF2C2C2C),
        ),
      ),
    );
  }

  Widget _buildTextField(
      TextEditingController controller, String hint) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hint,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }
}