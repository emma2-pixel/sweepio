import 'package:cloud_firestore/cloud_firestore.dart';
import 'planner.dart';

class PlanningService {
  final _db = FirebaseFirestore.instance;

  Future<List<PlannerTask>> loadAllTasksForHousehold(String hid) async {
    final rooms = await _db.collection('households/$hid/rooms').get();
    final List<PlannerTask> out = [];
    for (final r in rooms.docs) {
      final rid = r.id;
      final q = await _db.collection('households/$hid/rooms/$rid/tasks')
        .where('active', isEqualTo: true).get();
      for (final d in q.docs) {
        final m = d.data();
        out.add(PlannerTask(
          id: d.id,
          roomId: rid,
          label: (m['label'] ?? 'Tâche') as String,
          effort: (m['effort'] ?? 1) as int,
          freqDays: (m['freqDays'] ?? 7) as int,
          state: (m['state'] ?? 0.5) * 1.0,
          lastDoneAt: (m['lastDoneAt'] as Timestamp?)?.toDate() ?? DateTime.fromMillisecondsSinceEpoch(0),
        ));
      }
    }
    return out;
  }
}
