import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void setupFirebaseAuthMocks() {
  TestWidgetsFlutterBinding.ensureInitialized();

  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
    const MethodChannel('plugins.flutter.io/firebase_auth'),
    (MethodCall methodCall) async {
      if (methodCall.method == 'currentUser') {
        return null; // Not signed in initially.
      }
      if (methodCall.method == 'signInWithEmailAndPassword') {
        return {
          'uid': 'test_uid',
          'email': 'test@example.com',
        };
      }
      if (methodCall.method == 'createUserWithEmailAndPassword') {
        return {
          'uid': 'test_uid',
          'email': 'test@example.com',
        };
      }
      return null;
    },
  );
}
