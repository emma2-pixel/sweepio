import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HouseholdChoicePage extends StatelessWidget {
  const HouseholdChoicePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Votre foyer')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Choisissez une option pour démarrer', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => context.push('/household/create'),
              icon: const Icon(Icons.home_filled),
              label: const Text('Créer un nouveau foyer'),
            ),
            OutlinedButton.icon(
              onPressed: () => context.push('/household/join'),
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text('Rejoindre un foyer existant (QR)'),
            ),
            const SizedBox(height: 12),
            const Text('Astuce : le Chef de la maison peut générer un QR d’invitation depuis ses réglages.'),
          ],
        ),
      ),
    );
  }
}
