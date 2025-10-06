import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class RoomFormPage extends StatefulWidget {
  const RoomFormPage({super.key});

  @override
  State<RoomFormPage> createState() => _RoomFormPageState();
}

class _RoomFormPageState extends State<RoomFormPage> {
  final _formKey = GlobalKey<FormState>();
  String _type = 'Chambre';
  String _name = '';

  Future<void> _createRoom() async {
    final fs = FirebaseFirestore.instance;
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final hq = await fs.collection('households').where('createdBy', isEqualTo: uid).limit(1).get();
    final hid = hq.docs.isNotEmpty ? hq.docs.first.id : (await fs.collection('households').add({
      'name': 'Notre maison',
      'premium': false,
      'createdAt': FieldValue.serverTimestamp(),
      'createdBy': uid,
      'membersIds': [uid],
    })).id;

    final roomRef = await fs.collection('households/$hid/rooms').add({
      'type': _type,
      'name': _name.isEmpty ? _type : _name,
      'cleanlinessScore': 70,
      'createdAt': FieldValue.serverTimestamp(),
    });

    if (mounted) context.go('/tasks/catalog/${roomRef.id}/${_type.toLowerCase()}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nouvelle pièce')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              DropdownButtonFormField<String>(
                value: _type,
                items: const [
                  DropdownMenuItem(value: 'Chambre', child: Text('Chambre')),
                  DropdownMenuItem(value: 'Cuisine', child: Text('Cuisine')),
                  DropdownMenuItem(value: 'Salle de bain', child: Text('Salle de bain')),
                  DropdownMenuItem(value: 'Salon', child: Text('Salon')),
                ],
                onChanged: (v) => setState(() => _type = v ?? 'Chambre'),
                decoration: const InputDecoration(labelText: 'Type'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Nom de la pièce'),
                onChanged: (v) => _name = v,
                validator: (v) => (v == null || v.isEmpty) ? 'Nom requis' : null,
              ),
              const Spacer(),
              FilledButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) _createRoom();
                },
                child: const Text('Suivant'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
