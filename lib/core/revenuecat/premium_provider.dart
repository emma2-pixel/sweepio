import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'rc_service.dart';

final premiumStreamProvider = StreamProvider<CustomerInfo>((ref) {
  final svc = RCService();
  // start with a single current value
  final controller = StreamController<CustomerInfo>();
  svc.getCustomerInfo().then(controller.add).catchError((_) {});
  final sub = svc.customerInfoStream.listen(controller.add);
  ref.onDispose(() { sub.cancel(); controller.close(); });
  return controller.stream;
});

final isPremiumProvider = Provider<bool>((ref) {
  final info = ref.watch(premiumStreamProvider).maybeWhen(data: (i) => i, orElse: () => null);
  if (info == null) return false;
  return info.entitlements.active.containsKey('premium');
});
