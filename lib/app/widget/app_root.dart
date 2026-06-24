import 'package:ecowaste/app/ioc/ioc_container.dart';
import 'package:ecowaste/app/widget/tabbed_scaffold.dart';
import 'package:ecowaste/service/firebase/firebase_auth_service.dart';
import 'package:ecowaste/theme/theme_provider.dart';
import 'package:ecowaste/widget/common/fullscreen_hud.dart';
import 'package:flutter/material.dart';

import '../../pages/auth/login_page.dart';
import '../../service/settings_controller.dart';

class AppRoot extends StatefulWidget {
  static GlobalKey<NavigatorState> navKey = GlobalKey();
  const AppRoot({super.key});

  @override
  _AppRootState createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  ThemeMode _themeMode = ThemeMode.light;

  final _themeProvider = get<ThemeProvider>();
  final _authProvider = get<FirebaseAuthService>();
  final _settingsController = get<SettingsController>();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: _settingsController.settingsStream,
      builder: (context, settingsSnapshot) {
        if (settingsSnapshot.hasError || !settingsSnapshot.hasData) {
          return _buildFullScreenLogo();
        }

        final settings = settingsSnapshot.data!;
        _themeMode = settings.themeMode;

        return StreamBuilder(
          stream: _authProvider.authStateChanges,
          builder: (context, snapshot) {
            if (snapshot.hasError ||
                snapshot.connectionState == ConnectionState.waiting) {
              return _buildFullScreenLogo();
            }

            return MaterialApp(
                navigatorKey: AppRoot.navKey,
                title: 'EkoWaste',
                debugShowCheckedModeBanner: false,
                theme: _themeProvider.lightTheme,
                darkTheme: _themeProvider.darkTheme,
                themeMode: _themeMode,
                home: FullscreenHud(
                  child: snapshot.hasData ? TabbedScaffold() : LoginPage(),
                ));
          },
        );
      },
    );
  }

  Widget _buildFullScreenLogo() {
    return Center(
      child: SizedBox(
        width: 200,
        child: Container(
            padding: EdgeInsets.only(bottom: 20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'lib/assets/images/logo2.png',
                ),
                SizedBox(height: 50),
                SizedBox(
                  height: 30,
                  width: 30,
                  child: CircularProgressIndicator(
                    color: Colors.green,
                  ),
                )
              ],
            )),
      ),
    );
  }
}
