import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';

class CreateHouseholdPage extends StatefulWidget {
  const CreateHouseholdPage({super.key});

  @override
  State<CreateHouseholdPage> createState() => _CreateHouseholdPageState();
}

class _CreateHouseholdPageState extends State<CreateHouseholdPage> {
  final _name = TextEditingController(text: 'Notre maison');
  bool _busy = false;

  Future<void> _create() async {
    setState(() => _busy = true);
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final fs = FirebaseFirestore.instance;
    final ref = await fs.collection('households').add({
      'name': _name.text.trim(),
      'premium': false,
      'createdAt': FieldValue.serverTimestamp(),
      'createdBy': uid,
      'membersIds': [uid],
    });
    await ref.collection('members').doc(uid).set({
      'uid': uid,
      'displayName': FirebaseAuth.instance.currentUser!.displayName ?? 'Moi',
      'role': 'chief', 'coins': 0, 'streak': 0, 'notifHour': '19:00',
    });
    if (mounted) context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Créer un foyer')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Donnez un nom à votre foyer', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(controller: _name, decoration: const InputDecoration(labelText: 'Nom du foyer')),
            const Spacer(),
            FilledButton(
              onPressed: _busy ? null : _create,
              child: _busy ? const CircularProgressIndicator() : const Text('Créer le foyer'),
            )
          ],
        ),
      ),
    );
  }
}
