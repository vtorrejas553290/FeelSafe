import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    return const FirebaseOptions(
      apiKey: 'AIzaSyCjc5tN41agea7cN_ywJc2Oa1XqsbbR9jQ',
      appId: '1:406054054113:web:149874f5e1043466c56fa0',
      messagingSenderId: '406054054113',
      projectId: 'feelsafe-4d2db',
      databaseURL: 'https://feelsafe-4d2db-default-rtdb.firebaseio.com',
    );
  }
}
