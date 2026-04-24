import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ActivePetService {
  static final ActivePetService _instance = ActivePetService._internal();
  factory ActivePetService() => _instance;
  ActivePetService._internal();

  final _auth = FirebaseAuth.instance;

  String? activePetId;

  /// CLOUD SAVE ACTIVE PET
  Future<void> setActivePet(String petId) async {
    activePetId = petId;

    final user = _auth.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .set({
      'activePetId': petId,
    }, SetOptions(merge: true));
  }

  /// CLOUD LOAD ACTIVE PET
  Future<String?> loadActivePet() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    activePetId = doc.data()?['activePetId'];
    return activePetId;
  }
}