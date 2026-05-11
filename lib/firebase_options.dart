import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for ios - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDEpk2YYhbc8UE4VDo2ZMnsN1RJadg9NsQ',
    appId: '1:675613787842:web:6ba4140bda22bef5735d5b',
    messagingSenderId: '675613787842',
    projectId: 'serviceapp-3df63',
    authDomain: 'serviceapp-3df63.firebaseapp.com',
    storageBucket: 'serviceapp-3df63.firebasestorage.app',
    measurementId: 'G-CD6LKLF4PR',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyA6HubVEh0DSBEYz8MVZ6GgIRQYJZjUPYM',
    appId: '1:675613787842:android:ff2f0a374c3c1375735d5b',
    messagingSenderId: '675613787842',
    projectId: 'serviceapp-3df63',
    storageBucket: 'serviceapp-3df63.firebasestorage.app',
  );
}
