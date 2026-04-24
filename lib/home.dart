import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'add_pet_profile.dart';
import 'my_pets.dart';
import 'account_settings.dart';
import 'pet_dashboard.dart';
import 'active_pet_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  late final List<Widget> _pages = [
    const HomeContent(),
    const MyPetsScreen(),
    const Center(child: Text("Notifications")),
    const AccountSettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),

      /// ================= APP BAR =================
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFFFFF),
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        automaticallyImplyLeading: false,
        toolbarHeight: 100,

        centerTitle: _selectedIndex == 1 || _selectedIndex == 3,

        title: _selectedIndex == 1
            ? Text(
          'My Pets',
          style: GoogleFonts.balsamiqSans(
              fontSize: 24, fontWeight: FontWeight.bold),
        )
            : _selectedIndex == 3
            ? Text(
          'Account Settings',
          style: GoogleFonts.balsamiqSans(
              fontSize: 24, fontWeight: FontWeight.bold),
        )
            : Padding(
          padding: const EdgeInsets.only(left: 5, top: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hello, Pet Parent!',
                style: GoogleFonts.balsamiqSans(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFFFF6F62),
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Meet all your furry friends.',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),

        leading: (_selectedIndex == 1 || _selectedIndex == 3)
            ? IconButton(
          icon: const Icon(Icons.arrow_back,
              color: Color(0xFF2C2C2C)),
          onPressed: () => setState(() => _selectedIndex = 0),
        )
            : null,

        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            color: Colors.grey.withOpacity(0.2),
            height: 1,
          ),
        ),
      ),

      /// ================= BODY =================
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),

      /// ================= BOTTOM NAV =================
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        elevation: 0,
        currentIndex: _selectedIndex,
        selectedItemColor: const Color(0xFF6CCC77),
        unselectedItemColor: const Color(0xFF2C2C2C),
        onTap: (i) => setState(() => _selectedIndex = i),
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home_filled), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.pets), label: 'My Pets'),
          BottomNavigationBarItem(
              icon: Icon(Icons.notifications), label: 'Notifications'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

//
// ================= HOME CONTENT (FIREBASE CONNECTED) =================
//
class HomeContent extends StatelessWidget {
  const HomeContent({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Center(child: Text("Not logged in"));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(25),
      child: Column(
        children: [

          /// ➕ ADD PET CARD (UI SAME)
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const AddPetProfilePage(),
              ),
            ),
            child: Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: Colors.grey.withOpacity(0.3)),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_circle_outline,
                      size: 50, color: Colors.grey[400]),
                  const SizedBox(height: 10),
                  const Text(
                    'Add another furry friend',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 25),

          /// 🐶 FIREBASE PET CARD
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .doc(user.uid)
                .collection('pets')
                .snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const SizedBox();

              final pets = snapshot.data!.docs;
              if (pets.isEmpty) return const SizedBox();

              final activeId = ActivePetService().activePetId;

              QueryDocumentSnapshot pet;

              try {
                pet = pets.firstWhere((p) => p.id == activeId);
              } catch (_) {
                pet = pets.first;
              }

              return GestureDetector(
                onTap: () async {
                  await ActivePetService().setActivePet(pet.id);

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const PetDashboardScreen(),
                    ),
                  );
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 30),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(color: Colors.grey.withOpacity(0.3)),
                  ),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 60,
                        backgroundColor: const Color(0xFFE0E0E0),
                        backgroundImage: pet['image'] != null &&
                            pet['image'].toString().isNotEmpty
                            ? NetworkImage(pet['image'])
                            : null,
                      ),
                      const SizedBox(height: 15),
                      Text(
                        pet['name'] ?? '',
                        style: GoogleFonts.balsamiqSans(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${pet['breed']} • ${pet['age']}',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}