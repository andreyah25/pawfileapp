import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddMedicationRecordScreen extends StatefulWidget {
  final String petId;

  const AddMedicationRecordScreen({
    super.key,
    required this.petId,
  });

  @override
  State<AddMedicationRecordScreen> createState() =>
      _AddMedicationRecordScreenState();
}

class _AddMedicationRecordScreenState
    extends State<AddMedicationRecordScreen> {

  final TextEditingController medicine = TextEditingController();
  final TextEditingController dosage = TextEditingController();

  String? selectedPetId;
  String selectedTime = "07:15 AM";

  // COLOR PALETTE (UNCHANGED UI)
  static const Color _bgColor = Color(0xFFFFFFFF);
  static const Color _textColor = Color(0xFF2C2C2C);
  static const Color _buttonColor = Color(0xFF2D3F50);
  static const Color _navActive = Color(0xFF6CCC77);
  static const Color _borderColor = Color(0xFFCCCCCC);

  // ✅ FIREBASE SAVE
  Future<void> saveMedication() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('pets')
        .doc(widget.petId)
        .collection('medications')
        .add({
      "medicine": medicine.text,
      "dosage": dosage.text,
      "time": selectedTime,
      "timestamp": FieldValue.serverTimestamp(),
    });

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Medication saved")),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,

      appBar: AppBar(
        backgroundColor: _bgColor,
        elevation: 0,
        leading: const Icon(Icons.arrow_back, color: _textColor),
        title: const Text(
          'Add Medication Record',
          style: TextStyle(
            color: _textColor,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(color: _borderColor, height: 1.0),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // PET
            _buildLabel('Pet Selection'),
            _buildDropdownField('Select your pet'),
            const SizedBox(height: 25),

            // MEDICINE
            _buildLabel('Medicine Name'),
            _buildTextField('Enter medicine name', medicine),
            const SizedBox(height: 25),

            // DOSAGE
            _buildLabel('Dosage'),
            _buildTextField('e.g. 1 pill, 5ml', dosage),
            const SizedBox(height: 25),

            // TIME PICKER (YOUR UI STYLE PRESERVED)
            _buildLabel('Intake Time'),
            _buildTimePickerSection(),

            const SizedBox(height: 12),

            const Center(
              child: Text(
                'Select the preferred time for the daily dose.',
                style: TextStyle(
                  color: Color(0xFF9E9E9E),
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),

            const SizedBox(height: 40),

            // SAVE BUTTON
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: saveMedication,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _buttonColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Save Medication Record',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= UI HELPERS =================

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4.0, bottom: 8.0),
      child: Text(
        text,
        style: const TextStyle(
          color: _textColor,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildTextField(String hint, TextEditingController controller) {
    return TextField(
      controller: controller,
      cursorColor: _textColor,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: _textColor.withOpacity(0.4)),
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: _borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: _borderColor),
        ),
      ),
    );
  }

  Widget _buildDropdownField(String hint) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: _borderColor),
        borderRadius: BorderRadius.circular(18),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          hint: Text(
            hint,
            style: TextStyle(color: _textColor.withOpacity(0.4)),
          ),
          icon: const Icon(Icons.keyboard_arrow_down, color: _borderColor),
          items: const [],
          onChanged: (value) {
            selectedPetId = value;
          },
        ),
      ),
    );
  }

  // ================= TIME PICKER (FIXED + WORKING) =================

  Widget _buildTimePickerSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        border: Border.all(color: _borderColor),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _timeColumn(['07', '08', '09']),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              ':',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: _textColor,
              ),
            ),
          ),
          _timeColumn(['15', '30', '45']),
          const SizedBox(width: 20),
          _timeColumn(['AM', 'PM']),
        ],
      ),
    );
  }

  Widget _timeColumn(List<String> items) {
    return Column(
      children: items.map((item) {
        bool isSelected = selectedTime.contains(item);

        return GestureDetector(
          onTap: () {
            setState(() {
              selectedTime = item;
            });
          },
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 4),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: isSelected
                ? BoxDecoration(
              color: _buttonColor,
              borderRadius: BorderRadius.circular(10),
            )
                : null,
            child: Text(
              item,
              style: TextStyle(
                fontSize: 18,
                fontWeight:
                isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected
                    ? Colors.white
                    : _textColor.withOpacity(0.4),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}