import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool dark = false;
  bool sounds = true;
  String lang = 'fr';
  String hour = '19:00';

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return Scaffold(
      appBar: AppBar(title: const Text('Réglages')),
      body: ListView(
        children: [
          ListTile(
            title: const Text('Paramètres du compte'),
            subtitle: Text(uid ?? 'Non connecté'),
          ),
          const Divider(),
          SwitchListTile(value: dark, onChanged: (v) => setState(() => dark = v), title: const Text('Mode sombre')),
          SwitchListTile(value: sounds, onChanged: (v) => setState(() => sounds = v), title: const Text('Sons')),
          ListTile(title: const Text('Langue'), subtitle: Text(lang.toUpperCase())),
          ListTile(title: const Text('Paramètres de notification'), subtitle: Text('Heure : $hour')),
          const Divider(),
          ListTile(title: const Text('FAQ')),
          ListTile(title: const Text('Nous contacter')),
          const Divider(),
          ListTile(title: const Text('Politique de confidentialité')),
          ListTile(title: const Text('Conditions générales')),
          const Divider(),
          ListTile(
            title: const Text('Déconnexion'),
            onTap: () async => FirebaseAuth.instance.signOut(),
          ),
          ListTile(
            title: const Text('Supprimer mon compte'),
            onTap: () async {
              await FirebaseAuth.instance.currentUser?.delete();
            },
          ),
          const SizedBox(height: 12),
          const Center(child: Text('Sweepio 0.2.0')),
        ],
      ),
    );
  }
}
