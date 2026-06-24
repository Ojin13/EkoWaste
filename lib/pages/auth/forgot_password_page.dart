import 'package:ecowaste/theme/theme_extension.dart';
import 'package:ecowaste/utils/email_validator.dart';
import 'package:ecowaste/widget/common/error_message.dart';
import 'package:ecowaste/widget/input_field.dart';
import 'package:flutter/material.dart';

import '../../app/ioc/ioc_container.dart';
import '../../service/firebase/firebase_auth_service.dart';
import '../../theme/dark_theme.dart';
import '../../functions/notification_snackbar.dart';
import '../general/fullscreen_page_template.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  _ForgotPasswordPageState createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _authService = get<FirebaseAuthService>();
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String _errorMessage = '';
  bool _sent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FullscreenPageTemplate(
        appBarTitle: 'Reset password',
        body: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your email address:',
                style: headingTwo.copyWith(
                    color: Theme.of(context).appColors.nearBlack),
              ),
              SizedBox(height: 10),
              InputField(
                textEditingController: _emailController,
                initialText: _emailController.text,
                hint: 'email@address.com ...',
                label: '',
                allowEmptyValue: false,
                maxLines: 1,
                validatorMessage: 'Your email cannot be empty',
              ),
              SizedBox(height: 10),
              if (_errorMessage.isNotEmpty) ...[
                ErrorMessage(errorMessage: _errorMessage),
                SizedBox(height: 10),
              ],
              if (_sent) ...[
                Text(
                    'We have sent you an email with instructions on how to reset your password. Please check your inbox.',
                    style: headingFour.copyWith(
                        color: Theme.of(context).appColors.darkGreen)),
                SizedBox(height: 10),
              ] else ...[
                ElevatedButton(
                  onPressed: _submitForm,
                  child: Text('Reset password'),
                ),
              ],
            ],
          ),
        ));
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {}
    // Check if valid email format
    String? result = EmailValidator.validateEmail(_emailController.text);
    if (result != null) {
      setState(() {
        _errorMessage = result;
      });
      return;
    }

    // Send reset password email
    showSnackBar(context, "Sending email...");
    _authService.sendPasswordResetEmail(_emailController.text);
    setState(() {
      _errorMessage = '';
      _sent = true;
    });
  }
}
