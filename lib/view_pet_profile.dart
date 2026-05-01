import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ViewPetProfileScreen extends StatefulWidget {
  final String petId;

  const ViewPetProfileScreen({super.key, required this.petId});

  @override
  State<ViewPetProfileScreen> createState() => _ViewPetProfileScreenState();
}

class _ViewPetProfileScreenState extends State<ViewPetProfileScreen> {
  int selectedTab = 0;

  final user = FirebaseAuth.instance.currentUser;

  String get uid => user?.uid ?? "";

  // FIRESTORE PATHS
  CollectionReference get _vaccines => FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .collection('pets')
      .doc(widget.petId)
      .collection('vaccinations');

  CollectionReference get _medical => FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .collection('pets')
      .doc(widget.petId)
      .collection('medical');

  CollectionReference get _medication => FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .collection('pets')
      .doc(widget.petId)
      .collection('medication');

  CollectionReference get _vetVisits => FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .collection('pets')
      .doc(widget.petId)
      .collection('vetVisits');

  //STREAM BUILDER (OPTIMIZED)
  Widget _buildStream(CollectionReference ref, String collectionName) {
    return StreamBuilder<QuerySnapshot>(
      stream: ref.orderBy('timestamp', descending: true).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snapshot.data!.docs;

        if (docs.isEmpty) {
          return const Center(child: Text("No records yet"));
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final data = docs[index].data() as Map<String, dynamic>;

            return HistoryCard(
              title: data['vaccineName'] ?? data['title'] ?? '',
              subtitle: data['date'] ?? data['subtitle'] ?? '',
              icon: Icons.check_circle,
              iconColor: const Color(0xFF6CCC77),
            );
          },
        );
      },
    );
  }

  // UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const Icon(Icons.arrow_back, color: Color(0xFF2C2C2C)),
        title: const Text(
          'Pet Profile',
          style: TextStyle(
            color: Color(0xFF2C2C2C),
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
      ),


      body: ListView(
        children: [
          const SizedBox(height: 30),

          const CircleAvatar(
            radius: 65,
            backgroundImage: AssetImage('assets/lucky.png'),
          ),

          const SizedBox(height: 30),

          //TABS
          SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                TabItem(
                  label: 'Vaccines',
                  isActive: selectedTab == 0,
                  onTap: () => setState(() => selectedTab = 0),
                ),
                TabItem(
                  label: 'Medical History',
                  isActive: selectedTab == 1,
                  onTap: () => setState(() => selectedTab = 1),
                ),
                TabItem(
                  label: 'Medication',
                  isActive: selectedTab == 2,
                  onTap: () => setState(() => selectedTab = 2),
                ),
                TabItem(
                  label: 'Vet Visits',
                  isActive: selectedTab == 3,
                  onTap: () => setState(() => selectedTab = 3),
                ),
              ],
            ),
          ),

          // CONTENT
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Builder(
              builder: (_) {
                switch (selectedTab) {
                  case 0:
                    return _buildStream(_vaccines, "vaccinations");
                  case 1:
                    return _buildStream(_medical, "medical");
                  case 2:
                    return _buildStream(_medication, "medication");
                  case 3:
                    return _buildStream(_vetVisits, "vetVisits");
                  default:
                    return const SizedBox();
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

//  TAB ITEM
class TabItem extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const TabItem({
    super.key,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        margin: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          border: isActive
              ? const Border(
            bottom: BorderSide(color: Color(0xFF2C2C2C), width: 2),
          )
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? const Color(0xFF2C2C2C) : Colors.grey,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

// HISTORY CARD
class HistoryCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;

  const HistoryCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF2C2C2C),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(color: Colors.grey, fontSize: 13),
              ),
            ],
          ),
          Icon(icon, color: iconColor),
        ],
      ),
    );
  }
}