import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Je suis votre assistant de nettoyage ✨', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Organisez les tâches par pièces, motivez toute la famille avec des défis et recevez un petit plan chaque jour.'),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => context.go('/signin'),
              child: const Text('Se connecter / Créer un compte'),
            ),
          ],
        ),
      ),
    );
  }
}
