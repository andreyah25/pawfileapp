import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';

import 'pet_profile.dart';
import 'edit_pet_profile.dart';

class MyPetsScreen extends StatelessWidget {
  const MyPetsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .collection('pets')
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const CircularProgressIndicator();

        final pets = snapshot.data!.docs;

        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: pets.length,
          itemBuilder: (context, i) {
            final pet = pets[i];

            return Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundImage: pet['image'] != ''
                      ? NetworkImage(pet['image'])
                      : null,
                ),
                title: Text(pet['name']),
                subtitle: Text(pet['breed']),

                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PetProfileScreen(
                        petId: pet.id,
                        data: pet.data() as Map<String, dynamic>,
                      ),
                    ),
                  );
                },

                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EditPetProfileScreen(
                              petId: pet.id,
                              data: pet.data() as Map<String, dynamic>,
                            ),
                          ),
                        );
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () async {
                        final user = FirebaseAuth.instance.currentUser;

                        await FirebaseFirestore.instance
                            .collection('users')
                            .doc(user!.uid)
                            .collection('pets')
                            .doc(pet.id)
                            .delete();
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}