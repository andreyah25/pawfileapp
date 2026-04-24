import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PetService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  /// ================= CREATE USER =================
  Future<void> createUserIfNotExists() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final docRef = _db.collection('users').doc(user.uid);
    final doc = await docRef.get();

    if (!doc.exists) {
      await docRef.set({
        "email": user.email,
        "createdAt": Timestamp.now(),
      });
    }
  }

  /// ================= ADD PET =================
  Future<void> addPet({
    required String name,
    required String breed,
    required String age,
    required String image,
    required String weight,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _db.collection('users').doc(user.uid).collection('pets').add({
      "name": name,
      "breed": breed,
      "age": age,
      "weight": weight,
      "image": image,
      "createdAt": Timestamp.now(),
    });
  }

  /// ================= UPDATE PET =================
  Future<void> updatePet({
    required String petId,
    required Map<String, dynamic> data,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _db
        .collection('users')
        .doc(user.uid)
        .collection('pets')
        .doc(petId)
        .update(data);
  }

  /// ================= DELETE PET =================
  Future<void> deletePet(String petId) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _db
        .collection('users')
        .doc(user.uid)
        .collection('pets')
        .doc(petId)
        .delete();
  }
}