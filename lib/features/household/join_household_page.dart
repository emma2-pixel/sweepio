import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:go_router/go_router.dart';

class JoinHouseholdPage extends StatefulWidget {
  const JoinHouseholdPage({super.key});

  @override
  State<JoinHouseholdPage> createState() => _JoinHouseholdPageState();
}

class _JoinHouseholdPageState extends State<JoinHouseholdPage> {
  String? _error;

  Future<void> _handleLink(Uri uri) async {
    final hid = uri.queryParameters['hid'];
    final token = uri.queryParameters['token'];
    if (hid == null || token == null) {
      setState(() => _error = 'QR invalide');
      return;
    }
    final ref = FirebaseFirestore.instance.doc('households/$hid/invites/$token');
    final snap = await ref.get();
    if (!snap.exists) { setState(() => _error = 'Invitation expirée'); return; }
    final uid = FirebaseAuth.instance.currentUser!.uid;
    await FirebaseFirestore.instance.doc('households/$hid/members/$uid').set({
      'uid': uid, 'displayName': FirebaseAuth.instance.currentUser!.displayName ?? 'Moi',
      'role': 'member', 'coins': 0, 'streak': 0, 'notifHour': '19:00',
    }, SetOptions(merge: true));
    if (mounted) context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rejoindre un foyer')),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Scannez le QR fourni par le Chef de la maison', textAlign: TextAlign.center),
          ),
          Expanded(
            child: MobileScanner(
              onDetect: (capture) {
                final raw = capture.barcodes.first.rawValue;
                if (raw == null) return;
                try { _handleLink(Uri.parse(raw)); }
                catch (_) { setState(() => _error = 'QR non reconnu'); }
              },
            ),
          ),
          if (_error != null) Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(_error!, style: const TextStyle(color: Colors.red)),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
