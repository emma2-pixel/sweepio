import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class RoomsPage extends StatelessWidget {
  const RoomsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pièces'),
        actions: [
          IconButton(onPressed: () => context.push('/household/choice'), icon: const Icon(Icons.group_add)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/rooms/new'),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collectionGroup('rooms').snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snap.data!.docs;
          if (docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Text('Aucune pièce pour le moment'),
                  SizedBox(height: 8),
                  Text('Ajoutez votre première pièce avec le bouton +'),
                ],
              ),
            );
          }
          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (_, i) {
              final d = docs[i];
              final name = d.data()['name'] ?? 'Pièce';
              final score = d.data()['cleanlinessScore'] ?? 70;
              final rid = d.id;
              return ListTile(
                title: Text(name),
                subtitle: Text('Score propreté: $score/100'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/rooms/$rid'),
              );
            },
          );
        },
      ),
    );
  }
}
