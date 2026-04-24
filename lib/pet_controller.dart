import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PetController {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  /// 🔥 STREAM ALL PETS (REAL MULTI PET SOURCE)
  static Stream<QuerySnapshot> petsStream() {
    final user = _auth.currentUser;
    return _db.collection('users').doc(user!.uid).collection('pets').snapshots();
  }

  /// 🔥 SAVE SELECTED PET (CLOUD SYNC)
  static Future<void> setActivePet(String petId) async {
    final user = _auth.currentUser;
    await _db.collection('users').doc(user!.uid).update({
      'activePetId': petId,
    });
  }

  /// 🔥 GET ACTIVE PET STREAM (REAL-TIME SYNC ACROSS SCREENS)
  static Stream<String?> activePetStream() {
    final user = _auth.currentUser;

    return _db.collection('users').doc(user!.uid).snapshots().map((doc) {
      return doc.data()?['activePetId'];
    });
  }
}