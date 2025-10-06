import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../planning/planner.dart';
import '../planning/planning_service.dart';
import '../../core/notifications/notifications_service.dart';

class PlanningPage extends StatefulWidget {
  const PlanningPage({super.key});
  @override
  State<PlanningPage> createState() => _PlanningPageState();
}

class _PlanningPageState extends State<PlanningPage> {
  int _minutes = 20;
  List<PlannedItem> _plan = [];
  bool _loading = false;
  bool _premium = false;
  String? _hid;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final cg = await FirebaseFirestore.instance.collectionGroup('members')
      .where('uid', isEqualTo: uid).limit(1).get();
    if (cg.docs.isNotEmpty) {
      final path = cg.docs.first.reference.path; // households/{hid}/members/{uid}
      final hid = path.split('/')[1];
      final doc = await FirebaseFirestore.instance.doc('households/$hid').get();
      setState(() { _hid = hid; _premium = (doc.data()?['premium'] ?? false) as bool; });
    }
  }

  Future<void> _build() async {
    if (_hid == null) return;
    setState(() { _loading = true; _plan = []; });
    final tasks = await PlanningService().loadAllTasksForHousehold(_hid!);
    final engine = PlannerEngine();
    var plan = engine.buildPlan(tasks: tasks, budget: Duration(minutes: _minutes));
    if (!_premium && plan.length > 2) plan = plan.sublist(0, 2);
    setState(() { _plan = plan; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    final isPremium = ref.watch(isPremiumProvider);
    if (!isPremium && !_premiumChecked) {
      _premiumChecked = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PaywallPage()));
        setState(() {});
      });
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Planning du jour')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Combien de temps avez-vous aujourd’hui ?', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Wrap(spacing: 8, children: [
              for (final m in [10, 20, 30, 45])
                ChoiceChip(label: Text('$m min'), selected: _minutes == m, onSelected: (_) => setState(() => _minutes = m)),
            ]),
            const SizedBox(height: 12),
            Row(
              children: [
                FilledButton.icon(onPressed: _loading ? null : _build, icon: const Icon(Icons.play_arrow), label: const Text('Générer le plan')),
                const SizedBox(width: 8),
                OutlinedButton.icon(onPressed: () => NotificationsService.scheduleDaily('19:00', 'Europe/Paris'),
                  icon: const Icon(Icons.notifications_active_outlined), label: const Text('Rappel 19:00')),
              ],
            ),
            if (!_premium) Padding(
              padding: const EdgeInsets.only(top:8.0),
              child: Text('Aperçu gratuit: 2 tâches max — passez en Premium pour tout le plan.', style: Theme.of(context).textTheme.bodySmall),
            ),
            const SizedBox(height: 12),
            if (_loading) const LinearProgressIndicator(),
            Expanded(
              child: ListView.builder(
                itemCount: _plan.length,
                itemBuilder: (_, i) {
                  final it = _plan[i];
                  return Card(
                    child: ListTile(
                      title: Text(it.task.label),
                      subtitle: Text('Durée estimée: ${it.duration.inMinutes} min • Effort ${it.task.effort}/3'),
                      trailing: IconButton(
                        icon: const Icon(Icons.check_circle_outline),
                        onPressed: _hid == null ? null : () async {
                          // Validation → event "done"
                          await FirebaseFirestore.instance.collection('households/${_hid!}/task_events').add({
                            'taskId': it.task.id,
                            'roomId': it.task.roomId,
                            'memberId': FirebaseAuth.instance.currentUser!.uid,
                            'effort': it.task.effort,
                            'createdAt': FieldValue.serverTimestamp(),
                            'action': 'done',
                          });
                          if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tâche validée')));
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
