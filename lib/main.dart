import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'core/firebase/firebase_options.dart';
import 'core/firebase/firebase_init.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // --- Firebase ---
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;

  // Notifications locales (initialisation légère — planification plus tard)
  // await LocalNotifs.init(); // cf. core/notifications/local_notifs.dart (facultatif)

  runApp(const ProviderScope(child: SweepioApp()));
}
