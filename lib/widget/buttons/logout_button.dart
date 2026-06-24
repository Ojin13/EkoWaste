import 'package:ecowaste/theme/theme_extension.dart';
import 'package:flutter/material.dart';

import '../../app/ioc/ioc_container.dart';
import '../../pages/auth/login_page.dart';
import '../../service/firebase/firebase_auth_service.dart';
import '../../theme/dark_theme.dart';

class LogoutButton extends StatelessWidget {
  final _authService = get<FirebaseAuthService>();
  LogoutButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(contentPadding),
      child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
              padding: EdgeInsets.all(15),
              backgroundColor: Theme.of(context).appColors.deleteRed),
          onPressed: () {
            _authService.signOut();

            // Clear all navigation stacks
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (context) => LoginPage()),
              (route) => false,
            );
          },
          icon: Icon(
            Icons.logout,
            color: Theme.of(context).appColors.greenishWhite,
            size: 20,
          ),
          label: Text('Logout',
              style: headingFive.copyWith(
                  color: Theme.of(context).appColors.greenishWhite))),
    );
  }
}
