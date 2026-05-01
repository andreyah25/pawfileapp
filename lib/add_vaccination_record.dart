import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class AddVaccinationRecord extends StatelessWidget {
  final String petId;

  const AddVaccinationRecord({
    super.key,
    required this.petId,
  });

  @override
  Widget build(BuildContext context) {
    return AddVaccinationScreen(petId: petId);
  }
}

class AddVaccinationScreen extends StatefulWidget {
  final String petId;

  const AddVaccinationScreen({
    super.key,
    required this.petId,
  });

  @override
  State<AddVaccinationScreen> createState() => _AddVaccinationScreenState();
}

class _AddVaccinationScreenState extends State<AddVaccinationScreen> {
  final TextEditingController vaccineName = TextEditingController();
  final TextEditingController date = TextEditingController();
  final TextEditingController nextDate = TextEditingController();

  String? _selectedPet;
  List<DropdownMenuItem<String>> _petItems = [];
  bool _isLoadingPets = true;

  static const Color _bgColor = Color(0xFFFFFFFF);
  static const Color _textColor = Color(0xFF2C2C2C);
  static const Color _buttonColor = Color(0xFF2D3F50);
  static const Color _navActive = Color(0xFF6CCC77);
  static const Color _fieldBorder = Color(0xFFCCCCCC);

  @override
  void initState() {
    super.initState();
    _loadPets();
  }

  // ✅ LOAD PETS SAFELY
  Future<void> _loadPets() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('pets')
        .get();

    final items = snapshot.docs.map((doc) {
      final data = doc.data();
      final name = data['name'] ?? 'No Name';

      return DropdownMenuItem<String>(
        value: doc.id,
        child: Text(name),
      );
    }).toList();

    setState(() {
      _petItems = items;

      // ✅ only assign if exists
      final exists = items.any((item) => item.value == widget.petId);
      _selectedPet = exists ? widget.petId : null;

      _isLoadingPets = false;
    });
  }

  // DATE PICKER
  Future<void> _selectDate(TextEditingController controller) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF2D3F50),
              onPrimary: Colors.white,
              onSurface: Color(0xFF2C2C2C),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        controller.text = DateFormat('MM/dd/yyyy').format(picked);
      });
    }
  }

  // SAVE TO FIREBASE
  Future<void> saveVaccination() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    if (vaccineName.text.isEmpty ||
        date.text.isEmpty ||
        nextDate.text.isEmpty ||
        _selectedPet == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields")),
      );
      return;
    }

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('pets')
        .doc(_selectedPet)
        .collection('vaccinations')
        .add({
      "vaccineName": vaccineName.text,
      "date": date.text,
      "nextSchedule": nextDate.text,
      "timestamp": FieldValue.serverTimestamp(),
    });

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Vaccination saved")),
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Add Pet Vaccination',
          style: TextStyle(
            color: _textColor,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(color: _fieldBorder, height: 1.0),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabel('Pet Selection'),

            // ✅ HANDLE LOADING STATE
            _isLoadingPets
                ? const Center(child: CircularProgressIndicator())
                : _buildDropdownField('Select your pet'),

            const SizedBox(height: 20),

            _buildLabel('Vaccine Name'),
            _buildTextField('e.g. Rabies, DHPP, Bordetella', vaccineName),
            const SizedBox(height: 20),

            _buildLabel('Vaccination Date'),
            TextField(
              controller: date,
              readOnly: true,
              onTap: () => _selectDate(date),
              decoration: _inputDecoration('MM/DD/YYYY'),
            ),
            const SizedBox(height: 20),

            _buildLabel('Next Vaccination Schedule'),
            TextField(
              controller: nextDate,
              readOnly: true,
              onTap: () => _selectDate(nextDate),
              decoration: _inputDecoration('MM/DD/YYYY'),
            ),
            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: saveVaccination,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _buttonColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: const Text(
                  'Save Vaccination Record',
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

  // UI HELPERS

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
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
      decoration: _inputDecoration(hint),
    );
  }

  Widget _buildDropdownField(String hint) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        border: Border.all(color: _fieldBorder),
        borderRadius: BorderRadius.circular(15),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _petItems.any((item) => item.value == _selectedPet)
              ? _selectedPet
              : null,
          isExpanded: true,
          hint: Text(
            hint,
            style: TextStyle(color: _textColor.withOpacity(0.4)),
          ),
          icon: const Icon(Icons.keyboard_arrow_down, color: _fieldBorder),
          items: _petItems,
          onChanged: (value) {
            setState(() {
              _selectedPet = value;
            });
          },
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: _textColor.withOpacity(0.4)),
      contentPadding:
      const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: _fieldBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: _fieldBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: _buttonColor),
      ),
    );
  }
}