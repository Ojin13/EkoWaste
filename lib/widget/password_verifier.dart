import 'package:ecowaste/theme/theme_extension.dart';
import 'package:ecowaste/widget/common/error_message.dart';
import 'package:flutter/material.dart';

import '../app/ioc/ioc_container.dart';
import '../service/firebase/firebase_auth_service.dart';
import '../theme/dark_theme.dart';
import '../utils/password_validator.dart';
import 'input_field.dart';
import '../functions/notification_snackbar.dart';

class PasswordVerifier extends StatefulWidget {
  const PasswordVerifier({super.key});

  @override
  _PasswordVerifierState createState() => _PasswordVerifierState();
}

class _PasswordVerifierState extends State<PasswordVerifier> {
  final _authService = get<FirebaseAuthService>();
  final _newPasswordController = TextEditingController();
  final _newPasswordCheckController = TextEditingController();
  final _currentPasswordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String _errorMessage = '';

  @override
  void dispose() {
    _newPasswordController.dispose();
    _newPasswordCheckController.dispose();
    _currentPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInputHeader("Current password:"),
            InputField(
              textEditingController: _currentPasswordController,
              initialText: _currentPasswordController.text,
              hint: 'What is your current password?',
              hideText: true,
              label: '',
              allowEmptyValue: false,
              maxLines: 1,
              validatorMessage: 'Please enter your current password',
            ),
            SizedBox(height: 10),
            _buildInputHeader("New password:"),
            InputField(
              textEditingController: _newPasswordController,
              initialText: _newPasswordController.text,
              hint: 'Your new password',
              hideText: true,
              label: '',
              allowEmptyValue: false,
              maxLines: 1,
              validatorMessage: 'Your new password cannot be empty',
            ),
            SizedBox(height: 10),
            _buildInputHeader("Current password again:"),
            InputField(
              textEditingController: _newPasswordCheckController,
              initialText: _newPasswordCheckController.text,
              hint: 'Your new password again',
              hideText: true,
              label: '',
              allowEmptyValue: false,
              maxLines: 1,
              validatorMessage: 'Please enter your new password again',
            ),
            SizedBox(height: 10),
            if (_errorMessage.isNotEmpty) ...[
              ErrorMessage(errorMessage: _errorMessage),
            ],
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: _submitForm,
              child: Text('Change password'),
            )
          ],
        ));
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      // Check if new passwords match
      if (_newPasswordController.text != _newPasswordCheckController.text) {
        setState(() {
          _errorMessage = 'Passwords do not match';
        });
        return;
      }

      // Check if current password is correct
      bool correctCurrentPassword = await _authService
          .reauthenticateUser(_currentPasswordController.text);
      if (!correctCurrentPassword) {
        setState(() {
          _errorMessage = 'Current password is incorrect';
        });
        return;
      }

      // Check new password complexity
      String? complexity =
          PasswordValidator.validatePassword(_newPasswordController.text);
      if (complexity != null) {
        setState(() {
          _errorMessage = complexity;
        });
        return;
      }

      showSnackBar(context, "Password updated successfully!");
      await _authService.changeUserPassword(_newPasswordController.text);

      // Clear fields
      _currentPasswordController.clear();
      _newPasswordController.clear();
      _newPasswordCheckController.clear();

      setState(() {
        _errorMessage = '';
      });
    }
  }

  Widget _buildInputHeader(String title) {
    return Container(
      padding: EdgeInsets.only(top: 0, bottom: 5),
      child: Text(
        title,
        style:
            headingThree.copyWith(color: Theme.of(context).appColors.darkGreen),
      ),
    );
  }
}
