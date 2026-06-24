import 'package:ecowaste/model/user_data.dart';
import 'package:ecowaste/theme/light_theme.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:ecowaste/utils/date_time_formatter.dart';
import 'package:ecowaste/widget/password_verifier.dart';
import 'package:ecowaste/widget/username_changer.dart';
import 'package:flutter/material.dart';
import '../../app/ioc/ioc_container.dart';
import '../../service/firebase/firebase_auth_service.dart';
import '../../service/user_service.dart';
import '../../functions/confirmation_dialog.dart';
import '../../functions/notification_snackbar.dart';
import '../general/fullscreen_page_template.dart';

class AccountPage extends StatelessWidget {
  final _userService = get<UserService>();
  final _authService = get<FirebaseAuthService>();
  AccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    return FullscreenPageTemplate(
        appBarTitle: 'Account settings',
        body: StreamBuilder(
          stream: _userService.getUserStreamById(_authService.currentUser!.uid),
          builder: (context, snapshot) {
            return _buildAccountPageBody(
                snapshot.hasData ? snapshot.data! : UserData.empty(), context);
          },
        ));
  }

  Widget _buildAccountPageBody(UserData userData, BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildUsernameChanger(userData, context),
        _buildAccountMeta(userData, context),
        _buildPasswordChanger(context),
        _dangerZone(context),
      ],
    );
  }

  Widget _buildPasswordChanger(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Divider(color: Theme.of(context).appColors.baseGrey),
        _buildInputHeader("Change your password:", context),
        PasswordVerifier(),
      ],
    );
  }

  Widget _buildUsernameChanger(UserData userData, BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInputHeader("Change your username:", context),
        UsernameChanger(userId: _authService.currentUser!.uid),
        SizedBox(height: 20),
        Divider(color: Theme.of(context).appColors.baseGrey),
      ],
    );
  }

  Widget _buildAccountMeta(UserData userData, BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInputHeader("Your email:", context),
        Text(
          userData.email,
          style: headingThree.copyWith(
              color: Theme.of(context).appColors.darkGrey),
        ),
        SizedBox(height: 20),
        _buildInputHeader("Registration date:", context),
        Text(
          DateTimeFormatter.format(userData.createdDate),
          style: headingThree.copyWith(
              color: Theme.of(context).appColors.darkGrey),
        ),
        SizedBox(height: 20),
      ],
    );
  }

  Widget _buildInputHeader(String title, BuildContext context,
      {Color? customColor}) {
    return Container(
      padding: EdgeInsets.only(top: 20, bottom: 10),
      child: Text(
        title,
        style: customColor != null
            ? headingTwo.copyWith(color: customColor)
            : headingTwo.copyWith(color: Theme.of(context).appColors.nearBlack),
      ),
    );
  }

  Widget _dangerZone(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 20),
        Divider(color: Theme.of(context).appColors.baseGrey),
        _buildInputHeader("Danger zone:", context,
            customColor: Theme.of(context).appColors.deleteRed),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).appColors.deleteRed),
          onPressed: () async {
            _showDeleteDialog(context);
          },
          child: Text('Delete account'),
        ),
      ],
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showConfirmationDialog(
      context,
      'Delete your account?',
      'Are you sure you want to delete your account? This cannot be undone.',
      'Delete',
      () async {
        showSnackBar(context, "Account deleted successfully!");
        _authService.deleteAccount();
      },
    );
  }
}
