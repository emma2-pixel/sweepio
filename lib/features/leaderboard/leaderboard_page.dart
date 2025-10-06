import 'package:flutter/material.dart';

class LeaderboardPage extends StatelessWidget {
  const LeaderboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Maison')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          Text('Trophées', style: TextStyle(fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            Chip(label: Text('Bouche-à-oreille')),
            Chip(label: Text('C’est tout vert !')),
            Chip(label: Text('Un jour, une pièce')),
          ]),
          SizedBox(height: 16),
          Text('Défis', style: TextStyle(fontWeight: FontWeight.bold)),
          ListTile(title: Text('Défi de désencombrement'), subtitle: Text('31 tâches')),
          ListTile(title: Text('Défi de déménagement'), subtitle: Text('23 tâches')),
          SizedBox(height: 16),
          Text('Classement', style: TextStyle(fontWeight: FontWeight.bold)),
          ListTile(leading: Text('1'), title: Text('Vous'), trailing: Text('0 pts')),
        ],
      ),
    );
  }
}
