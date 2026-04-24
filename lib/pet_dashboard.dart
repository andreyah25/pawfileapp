import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'add_pet_profile.dart';
import 'active_pet_service.dart';

import 'add_vaccination_record.dart';
import 'add_medical_record.dart';
import 'add_vet_visit_record.dart';
import 'add_medication_take.dart';

class PetDashboardScreen extends StatefulWidget {
  const PetDashboardScreen({super.key});

  @override
  State<PetDashboardScreen> createState() => _PetDashboardScreenState();
}

class _PetDashboardScreenState extends State<PetDashboardScreen> {
  final user = FirebaseAuth.instance.currentUser;
  Stream<QuerySnapshot>? petStream;

  String? selectedPetId;

  @override
  void initState() {
    super.initState();
    loadSelectedPet();

    if (user != null) {
      petStream = FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .collection('pets')
          .snapshots();
    }
  }

  Future<void> loadSelectedPet() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedPetId = prefs.getString('selectedPetId');
    });
  }

  @override
  Widget build(BuildContext context) {
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text("User not logged in")),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      endDrawer: _buildDrawer(context),

      appBar: AppBar(
        backgroundColor: const Color(0xFFFFFFFF),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 100,
        centerTitle: true,
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF2C2C2C)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Pet Dashboard',
          style: GoogleFonts.balsamiqSans(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF2C2C2C),
          ),
        ),
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu, color: Color(0xFF2C2C2C)),
              onPressed: () => Scaffold.of(context).openEndDrawer(),
            ),
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            StreamBuilder<QuerySnapshot>(
              stream: petStream,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data!.docs;

                if (docs.isEmpty) {
                  return Column(
                    children: [
                      const SizedBox(height: 40),
                      const Text("No pets yet"),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AddPetProfilePage(),
                            ),
                          );
                        },
                        child: const Text("Add Pet"),
                      ),
                    ],
                  );
                }

                Future.microtask(() async {
                  final prefs = await SharedPreferences.getInstance();
                  if (prefs.getString('selectedPetId') == null) {
                    await prefs.setString('selectedPetId', docs.first.id);
                  }
                });

                QueryDocumentSnapshot pet = docs.first;

                final activeId =
                    selectedPetId ?? ActivePetService().activePetId;

                if (activeId != null) {
                  for (var doc in docs) {
                    if (doc.id == activeId) {
                      pet = doc;
                      break;
                    }
                  }
                }

                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 30),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(
                        color: Colors.grey.withValues(alpha: 0.2)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      )
                    ],
                  ),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 65,
                        backgroundColor: const Color(0xFFE0E0E0),
                        backgroundImage:
                        (pet['image'] != null &&
                            pet['image'].toString().isNotEmpty)
                            ? NetworkImage(pet['image'])
                            : null,
                      ),
                      const SizedBox(height: 15),
                      Text(
                        pet['name'] ?? 'No Name',
                        style: GoogleFonts.balsamiqSans(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF2C2C2C),
                        ),
                      ),
                      Text(
                        '${pet['breed'] ?? ''} • ${pet['age'] ?? ''}',
                        style: const TextStyle(
                            color: Colors.grey, fontSize: 16),
                      ),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 30),

            Text(
              'Quick Actions',
              style: GoogleFonts.balsamiqSans(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2C2C2C),
              ),
            ),

            const SizedBox(height: 15),

            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,
              childAspectRatio: 1.8,
              children: [
                _buildActionButton(context, Icons.medical_services_outlined,
                    'Add Vaccine', const Color(0xFFFFF9C4)),
                _buildActionButton(context, Icons.note_add_outlined,
                    'Add Medical\nRecord', const Color(0xFFFFF9C4)),
                _buildActionButton(context, Icons.home_work_outlined,
                    'Add Vet Visit', const Color(0xFFFFF9C4)),
                _buildActionButton(context, Icons.medication_outlined,
                    'Add Medication\nTake', const Color(0xFFFFF9C4)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          const SizedBox(height: 60),
          _drawerItem("Dashboard", true, () => Navigator.pop(context)),
          _drawerItem("Vaccination History", false, () {}),
          _drawerItem("Medical History", false, () {}),
          _drawerItem("Veterinary Visit History", false, () {}),
          _drawerItem("Medication List", false, () {}),
          _drawerItem("Medication History", false, () {}),
          _drawerItem("Account Settings", false, () {}),
          const Spacer(),
        ],
      ),
    );
  }

  Widget _drawerItem(String title, bool selected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF2D3F50) : Colors.transparent,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                color: selected ? Colors.white : Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ✅ CLEAN + SAFE ACTION HANDLER
  Widget _buildActionButton(
      BuildContext context, IconData icon, String label, Color iconBgColor) {
    return InkWell(
      onTap: () async {
        final prefs = await SharedPreferences.getInstance();
        final petId =
            selectedPetId ?? prefs.getString('selectedPetId');

        if (!mounted) return;

        if (petId == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("No pet selected")),
          );
          return;
        }

        if (label == 'Add Vaccine') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddVaccinationRecord(petId: petId),
            ),
          );
        } else if (label == 'Add Medical\nRecord') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddMedicalRecordScreen(petId: petId),
            ),
          );
        } else if (label == 'Add Vet Visit') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddVetVisitScreen(petId: petId),
            ),
          );
        } else if (label == 'Add Medication\nTake') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddMedicationRecordScreen(petId: petId),
            ),
          );
        }
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconBgColor,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 20, color: const Color(0xFF2C2C2C)),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}