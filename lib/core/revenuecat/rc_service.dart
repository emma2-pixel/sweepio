import 'dart:async';
import 'package:purchases_flutter/purchases_flutter.dart';

class RCService {
  static final RCService _i = RCService._();
  RCService._();
  factory RCService() => _i;

  final _controller = StreamController<CustomerInfo>.broadcast();
  bool _configured = false;
  String? _currentAppUserId;

  // ⚠️ Remplace par ta clé publique RevenueCat
  static const String publicSdkKey = 'RC_PUBLIC_SDK_KEY';

  Future<void> configure() async {
    if (_configured) return;
    await Purchases.setLogLevel(LogLevel.warn);
    await Purchases.configure(PurchasesConfiguration(publicSdkKey));
    Purchases.addCustomerInfoUpdateListener((info) {
      _controller.add(info);
    });
    _configured = true;
  }

  Stream<CustomerInfo> get customerInfoStream => _controller.stream;

  Future<CustomerInfo> getCustomerInfo() => Purchases.getCustomerInfo();

  Future<void> logInHousehold(String hid) async {
    await configure();
    final appUserId = 'household_$hid';
    if (_currentAppUserId == appUserId) return;
    await Purchases.logIn(appUserId);
    _currentAppUserId = appUserId;
    final info = await Purchases.getCustomerInfo();
    _controller.add(info);
  }

  Future<bool> purchasePremium({String offeringId = 'default'}) async {
    final offerings = await Purchases.getOfferings();
    final current = offerings.current;
    if (current == null) return false;
    final pkg = current.annual ?? current.monthly ?? (current.availablePackages.isNotEmpty ? current.availablePackages.first : null);
    if (pkg == null) return false;
    final pi = await Purchases.purchasePackage(pkg);
    return pi.entitlements.active.containsKey('premium');
  }
}
