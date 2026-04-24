import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PetProfileScreen extends StatelessWidget {
  final String petId;
  final Map<String, dynamic> data;

  const PetProfileScreen({
    super.key,
    required this.petId,
    required this.data,
  });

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
          'Pet Profile',
          style: GoogleFonts.balsamiqSans(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF2C2C2C),
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(
            color: Colors.grey.withOpacity(0.2),
            height: 1.0,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 30),

            // --- PET IMAGE ---
            CircleAvatar(
              radius: 75,
              backgroundColor: const Color(0xFFE0E0E0),
              backgroundImage: data['image'] != null && data['image'] != ''
                  ? NetworkImage(data['image'])
                  : null,
              child: (data['image'] == null || data['image'] == '')
                  ? const Icon(Icons.pets, size: 50, color: Colors.grey)
                  : null,
            ),

            const SizedBox(height: 15),

            // --- PET NAME ---
            Text(
              data['name'] ?? 'No Name',
              style: GoogleFonts.balsamiqSans(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2C2C2C),
              ),
            ),

            const SizedBox(height: 25),

            // --- INFO CARDS ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildInfoCard('AGE', data['age'] ?? 'N/A'),
                  _buildInfoCard('BREED', data['breed'] ?? 'N/A'),
                  _buildInfoCard('WEIGHT', data['weight'] ?? 'N/A'),
                ],
              ),
            ),

            const SizedBox(height: 35),

            // --- HEALTH CATEGORY BUTTONS ---
            Container(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: Colors.grey.withOpacity(0.2)),
                ),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                    vertical: 18, horizontal: 20),
                child: Row(
                  children: [
                    _buildCategoryButton('Vaccines', false),
                    _buildCategoryButton('Medical History', false),
                    _buildCategoryButton('Medication', true),
                    _buildCategoryButton('Vet Visits', false),
                  ],
                ),
              ),
            ),

            // --- MEDICATION LIST ITEM (STATIC UI KEPT) ---
            Padding(
              padding: const EdgeInsets.all(20),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.withOpacity(0.2)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Vitamin Supplement',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Next: April 20, 2026',
                          style: TextStyle(
                              color: Colors.grey[600], fontSize: 13),
                        ),
                      ],
                    ),
                    const Spacer(),
                    const Icon(Icons.check_circle,
                        color: Color(0xFF6CCC77)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(String label, String value) {
    return Container(
      width: 105,
      padding: const EdgeInsets.symmetric(vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
                color: Colors.grey,
                fontSize: 11,
                fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: Color(0xFF2C2C2C),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryButton(String text, bool isActive) {
    return Padding(
      padding: const EdgeInsets.only(right: 25),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          debugPrint('Button Tapped: $text');
        },
        child: Text(
          text,
          style: TextStyle(
            color: isActive
                ? const Color(0xFF2C2C2C)
                : Colors.grey,
            fontWeight:
            isActive ? FontWeight.bold : FontWeight.normal,
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}