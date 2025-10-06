import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

final Map<String, List<Map<String, dynamic>>> kTemplates = {
  'chambre': [
    {'label': 'Changer les draps de lit', 'effort': 2, 'freqDays': 14},
    {'label': 'Aspirer le sol', 'effort': 2, 'freqDays': 7},
    {'label': 'Dépoussiérer meubles et luminaires', 'effort': 1, 'freqDays': 7},
    {'label': 'Nettoyer les fenêtres', 'effort': 3, 'freqDays': 30},
  ],
  'cuisine': [
    {'label': 'Plan de travail', 'effort': 1, 'freqDays': 2},
    {'label': 'Évier & robinet', 'effort': 1, 'freqDays': 2},
    {'label': 'Sol (balai + serpillière)', 'effort': 2, 'freqDays': 3},
    {'label': 'Four & plaques', 'effort': 3, 'freqDays': 14},
  ],
  'salle de bain': [
    {'label': 'Lavabo & miroir', 'effort': 1, 'freqDays': 3},
    {'label': 'Douche / baignoire', 'effort': 2, 'freqDays': 7},
    {'label': 'WC', 'effort': 2, 'freqDays': 3},
    {'label': 'Sol', 'effort': 1, 'freqDays': 3},
  ],
  'salon': [
    {'label': 'Poussière (tables, TV)', 'effort': 1, 'freqDays': 7},
    {'label': 'Aspiration tapis', 'effort': 2, 'freqDays': 7},
    {'label': 'Vitres', 'effort': 3, 'freqDays': 45},
  ],
};

class TaskCatalogPage extends StatefulWidget {
  const TaskCatalogPage({super.key, required this.roomId, required this.roomType});
  final String roomId;
  final String roomType;

  @override
  State<TaskCatalogPage> createState() => _TaskCatalogPageState();
}

class _TaskCatalogPageState extends State<TaskCatalogPage> {
  final Map<int, bool> _checked = {};
  bool _busy = false;

  List<Map<String, dynamic>> get _items {
    final key = widget.roomType.toLowerCase();
    return kTemplates[key] ?? kTemplates['chambre']!;
  }

  Future<void> _createTasks() async {
    setState(() => _busy = true);
    // Récupérer le chemin de la room
    final roomRef = await FirebaseFirestore.instance.collectionGroup('rooms')
        .where(FieldPath.documentId, isEqualTo: widget.roomId).get();
    if (roomRef.docs.isEmpty) { setState(() => _busy = false); return; }
    final ridPath = roomRef.docs.first.reference.path; // households/{hid}/rooms/{rid}
    final tasksRef = FirebaseFirestore.instance.collection(f"{ridPath}/tasks");

    final batch = FirebaseFirestore.instance.batch();
    for (var i = 0; i < _items.length; i++) {
      if (_checked[i] != false) {
        final it = _items[i];
        final docRef = tasksRef.doc();
        batch.set(docRef, {
          'label': it['label'],
          'effort': it['effort'],
          'freqDays': it['freqDays'],
          'state': 0.5,
          'active': true,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    }
    await batch.commit();
    if (mounted) Navigator.of(context).pop(); // retour à la pièce
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choisir des tâches')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Sélection pour ${widget.roomType}', style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: _items.length,
                itemBuilder: (_, i) {
                  final it = _items[i];
                  final checked = _checked[i] ?? true;
                  return CheckboxListTile(
                    value: checked,
                    onChanged: (v) => setState(() => _checked[i] = v ?? false),
                    title: Text(it['label'] as String),
                    subtitle: Text('Effort ${it['effort']} • Tous les ${it['freqDays']} j'),
                  );
                },
              ),
            ),
            FilledButton(
              onPressed: _busy ? null : _createTasks,
              child: _busy ? const CircularProgressIndicator() : const Text('Créer'),
            ),
          ],
        ),
      ),
    );
  }
}
