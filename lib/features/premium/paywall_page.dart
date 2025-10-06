import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/revenuecat/rc_service.dart';
import '../../core/revenuecat/premium_provider.dart';

class PaywallPage extends ConsumerStatefulWidget {
  const PaywallPage({super.key});

  @override
  ConsumerState<PaywallPage> createState() => _PaywallPageState();
}

class _PaywallPageState extends ConsumerState<PaywallPage> {
  bool _busy = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    final isPremium = ref.watch(isPremiumProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Premium')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Atteignez plus de résultats ✨', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            const Text('Débloquez le planning quotidien intelligent pour votre foyer.'),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(Icons.calendar_month_outlined),
                title: const Text('Planning intelligent chaque jour'),
                subtitle: const Text('Le meilleur lot de tâches selon votre temps disponible.'),
              ),
            ),
            const Spacer(),
            if (_error != null) ...[
              Text(_error!, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 8),
            ],
            FilledButton(
              onPressed: isPremium || _busy ? null : () async {
                setState(() { _busy = true; _error = null; });
                try {
                  final ok = await RCService().purchasePremium();
                  if (!mounted) return;
                  if (ok) Navigator.pop(context, true);
                  else setState(() => _error = 'Achat non conclu.');
                } catch (e) {
                  if (!mounted) return;
                  setState(() => _error = e.toString());
                } finally {
                  if (mounted) setState(() => _busy = false);
                }
              },
              child: Text(isPremium ? 'Premium actif' : 'Activer Premium'),
            )
          ],
        ),
      ),
    );
  }
}
