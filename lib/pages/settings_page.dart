import 'package:ecowaste/theme/theme_extension.dart';
import 'package:flutter/material.dart';

import '../app/ioc/ioc_container.dart';
import '../service/settings_controller.dart';
import '../theme/dark_theme.dart';
import 'general/fullscreen_page_template.dart';

class SettingsPage extends StatelessWidget {
  final _settingsController = get<SettingsController>();
  SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return FullscreenPageTemplate(
      appBarTitle: 'Settings',
      body: StreamBuilder(
        stream: _settingsController.settingsStream,
        builder: (context, settingsSnapshot) {
          if (settingsSnapshot.hasError || !settingsSnapshot.hasData) {
            return CircularProgressIndicator();
          }

          final settings = settingsSnapshot.data!;

          return SwitchListTile(
            title: Text('Dark mode',
                style: headingFour.copyWith(
                    color: Theme.of(context).appColors.nearBlack)),
            value: settings.themeMode == ThemeMode.dark,
            onChanged: (value) {
              _settingsController
                  .updateThemeMode(value ? ThemeMode.dark : ThemeMode.light);
              _settingsController.getSharedPref();
            },
          );
        },
      ),
    );
  }
}
