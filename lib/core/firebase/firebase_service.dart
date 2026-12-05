import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Firebase bootstrap: Analytics and Crashlytics. Safe when the platform
/// config files are absent (tests, local builds): init just reports false.
/// This app only READS Firestore (config/app_control); it never writes.
class FirebaseService {
  static bool ready = false;

  static Future<void> init() async {
    if (kIsWeb) return;
    try {
      await Firebase.initializeApp();
      ready = true;
      if (!kDebugMode) {
        FlutterError.onError =
            FirebaseCrashlytics.instance.recordFlutterFatalError;
        PlatformDispatcher.instance.onError = (error, stack) {
          FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
          return true;
        };
      }
      await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
        !kDebugMode,
      );
      await FirebaseAnalytics.instance.logAppOpen();
    } catch (e) {
      ready = false;
      debugPrint('Firebase not configured: $e');
    }
  }

  /// Logs an analytics event. No-op when Firebase is not configured.
  static Future<void> log(String name, [Map<String, Object>? params]) async {
    if (!ready) return;
    try {
      await FirebaseAnalytics.instance.logEvent(name: name, parameters: params);
    } catch (_) {}
  }
}
