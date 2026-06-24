import 'package:ecowaste/app/ioc/ioc_container.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'app/widget/app_root.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    /*
    Since App Check is enforced on all firebase services we need to register
    debug token for each device/emulator used when developing/debugging. To get
    this debug token hard-restart the app in Android Studio and search for
    "Enter this debug secret into the allow list in the Firebase Console for your project"
    in the build log console. Than paste the generated token to the Firebase console
    App Check settings. This needs to be done only once for each debug device.

    AND DO NOT SHARE THE DEBUG KEY WITH ANYONE AS IT IS BASICALLY A KEY TO THE WHOLE KINGDOM!

    await FirebaseAppCheck.instance.activate(
      androidProvider: kDebugMode // This is auto-turned on in Android Studio
          ? AndroidProvider.debug // Use debug during development
          : AndroidProvider.playIntegrity, // Use Play Integrity in release
    );
     */
  } catch (e) {
    print('Error: $e');
  }

  IocContainer.setup();

  debugPaintSizeEnabled = false;
  runApp(AppRoot());
}
