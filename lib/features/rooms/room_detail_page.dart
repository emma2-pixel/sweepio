import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class RoomDetailPage extends StatelessWidget {
  const RoomDetailPage({super.key, required this.roomId});
  final String roomId;

  Future<String?> _currentHid() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final cg = await FirebaseFirestore.instance.collectionGroup('members')
      .where('uid', isEqualTo: uid).limit(1).get();
    if (cg.docs.isEmpty) return null;
    final path = cg.docs.first.reference.path; // households/{hid}/members/{uid}
    return path.split('/')[1];
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> _tasks(String hid) {
    return FirebaseFirestore.instance
        .collection('households/$hid/rooms/$roomId/tasks')
        .where('active', isEqualTo: true)
        .orderBy('label')
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return FutureBuilder<String?>(
      future: _currentHid(),
      builder: (context, hidSnap) {
        if (hidSnap.connectionState != ConnectionState.done) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final hid = hidSnap.data;
        if (hid == null) return const Scaffold(body: Center(child: Text('Aucun foyer')));
        return Scaffold(
          appBar: AppBar(title: const Text('Tâches de la pièce')),
          body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _tasks(hid),
            builder: (context, ss) {
              if (!ss.hasData) return const Center(child: CircularProgressIndicator());
              final docs = ss.data!.docs;
              if (docs.isEmpty) return const Center(child: Text('Aucune tâche.'));
              return ListView.separated(
                itemCount: docs.length,
                separatorBuilder: (_, __) => const Divider(height: 0),
                itemBuilder: (_, i) {
                  final d = docs[i];
                  final m = d.data();
                  final label = m['label'] ?? 'Tâche';
                  final effort = (m['effort'] ?? 1) as int;
                  final freq = (m['freqDays'] ?? 7) as int;
                  final tid = d.id;
                  return CheckboxListTile(
                    value: false,
                    onChanged: (_) async {
                      // MAJ lastDoneAt
                      await d.reference.update({'lastDoneAt': FieldValue.serverTimestamp()});
                      // Event pour Cloud Functions (coins + classements)
                      await FirebaseFirestore.instance.collection('households/$hid/task_events').add({
                        'taskId': tid,
                        'roomId': roomId,
                        'memberId': uid,
                        'effort': effort,
                        'createdAt': FieldValue.serverTimestamp(),
                        'action': 'done',
                      });
                      // Feedback
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$label validée ✨')));
                      }
                    },
                    title: Text(label),
                    subtitle: Text('Effort $effort • Tous les $freq j'),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}
