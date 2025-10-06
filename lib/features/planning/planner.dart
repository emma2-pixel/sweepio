import 'dart:math';

class PlannerTask {
  PlannerTask({
    required this.taskId,
    required this.roomId,
    required this.roomName,
    required this.label,
    required this.effort,
    required this.freqDays,
    this.state = 0.5,
    this.lastDoneAt,
  });

  final String taskId;
  final String roomId;
  final String roomName;
  final String label;
  final int effort;   // 1..3
  final int freqDays; // jours
  final double state; // 0..1
  final DateTime? lastDoneAt;
}

class PlannedItem {
  PlannedItem(this.task, this.estimatedMinutes);
  final PlannerTask task;
  final int estimatedMinutes;
}

class Planner {
  static int estimateMinutes(int effort) {
    switch (effort) {
      case 1: return 6;
      case 2: return 15;
      default: return 30;
    }
  }

  static double _urgency(PlannerTask t, DateTime now) {
    final last = t.lastDoneAt ?? DateTime.fromMillisecondsSinceEpoch(0);
    final days = now.difference(last).inDays;
    final u = (days - t.freqDays);
    return u < 0 ? 0 : u.toDouble();
  }

  static double _impact(PlannerTask t, DateTime now) {
    const a = 0.6; // poids urgence
    const b = 0.4; // poids état
    final dirt = 1 - t.state; // 0..1
    return a * _urgency(t, now) + b * dirt;
  }

  /// V2 — Knapsack exact (O(n*W)): maximise la somme des impacts sous contrainte de minutes.
  static List<PlannedItem> buildPlanKnapsack(List<PlannerTask> tasks, Duration budget, DateTime now) {
    final n = tasks.length;
    final W = max(0, budget.inMinutes);
    if (n == 0 || W == 0) return [];

    final weights = List<int>.generate(n, (i) => max(1, estimateMinutes(tasks[i].effort)));
    final values = List<double>.generate(n, (i) => _impact(tasks[i], now));

    // DP tables
    final dp = List.generate(n + 1, (_) => List<double>.filled(W + 1, 0.0));
    final keep = List.generate(n + 1, (_) => List<bool>.filled(W + 1, false));

    for (var i = 1; i <= n; i++) {
      for (var w = 0; w <= W; w++) {
        final wi = weights[i - 1];
        final vi = values[i - 1];
        final without = dp[i - 1][w];
        double withV = -1e9;
        if (wi <= w) withV = dp[i - 1][w - wi] + vi;
        if (withV > without) {
          dp[i][w] = withV;
          keep[i][w] = true;
        } else {
          dp[i][w] = without;
        }
      }
    }

    // Reconstruct solution
    final res = <PlannedItem>[];
    var w = W;
    for (var i = n; i >= 1; i--) {
      if (keep[i][w]) {
        final idx = i - 1;
        res.add(PlannedItem(tasks[idx], weights[idx]));
        w -= weights[idx];
      }
    }
    // inverse pour ordre lisible
    return res.reversed.toList();
  }
}
