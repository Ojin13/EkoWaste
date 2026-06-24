import 'package:ecowaste/app/ioc/ioc_container.dart';
import 'package:ecowaste/enums/route_names.dart';
import 'package:ecowaste/pages/general/fullscreen_page_template.dart';
import 'package:ecowaste/service/auth/google_signup.dart';
import 'package:ecowaste/service/firebase/firebase_auth_service.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:ecowaste/utils/email_validator.dart';
import 'package:ecowaste/utils/password_validator.dart';
import 'package:ecowaste/theme/light_theme.dart';
import 'package:ecowaste/utils/username_validator.dart';
import 'package:ecowaste/widget/common/error_message.dart';
import 'package:ecowaste/widget/input_field.dart';
import 'package:ecowaste/functions/pushNamedMaterialRoute.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../widget/common/fullscreen_hud.dart';
import 'forgot_password_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => LoginPageState();
}

class LoginPageState extends State<LoginPage> {
  final _authProvider = get<FirebaseAuthService>();
  String _errorMessage = '';
  bool _isRegistering = false;

  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _googleSinnIn = GoogleSignup();

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FullscreenPageTemplate(
      showAppBar: false,
      body: _buildLoginPage(),
    );
  }

  Widget _buildLoginPage() {
    return Container(
      padding: EdgeInsets.all(contentPadding),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildLogo(),
          _buildWarningPanel(),
          Form(
            key: _formKey,
            child: Column(
              children: [
                ..._buildInputFields(),
                if (_errorMessage.isNotEmpty) ...[
                  Container(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: ErrorMessage(errorMessage: _errorMessage),
                  )
                ],
                _buildActionButton(),
                _buildGoogleSignInButton(),
                _buildModeSwitch(),
                _buildForgotPasswordButton(),
              ],
            ),
          )
        ],
      ),
    );
  }

  String? _validateEmail(String? value) {
    String? result = EmailValidator.validateEmail(value);

    if (result != null) {
      return result;
    }

    return null;
  }

  Widget _buildGoogleSignInButton() {
    return GestureDetector(
      onTap: () async {
        try {
          // FullscreenHud.of(context).show();
          await _googleSinnIn.handleSignIn();
          FullscreenHud.of(context).hide();
        } catch (e) {
          print(e);
          FullscreenHud.of(context).hide();
        }
      },
      child: SvgPicture.asset(
        'lib/assets/images/google_sign_in.svg',
        width: 200,
      ),
    );
  }

  Widget _buildModeSwitch() {
    return SizedBox(
        width: double.infinity,
        child: Center(
          child: TextButton(
            onPressed: () {
              setState(() {
                _isRegistering = !_isRegistering;
              });
            },
            child: Text(
                _isRegistering
                    ? 'Already have an account? Login'
                    : "Don't have an account? Register",
                style: headingFive.copyWith(
                    color: Theme.of(context).appColors.darkGrey)),
          ),
        ));
  }

  Widget _buildForgotPasswordButton() {
    return SizedBox(
        width: double.infinity,
        child: Center(
          child: TextButton(
            onPressed: pushRoute(context,
                name: RouteNames.forgotPasswordPage.toString(),
                page: ForgotPasswordPage()),
            child: Text('Forgot Password?',
                style: headingFive.copyWith(
                    color: Theme.of(context).appColors.darkGrey)),
          ),
        ));
  }

  Widget _buildActionButton() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 15, horizontal: 80),
      child: ElevatedButton(
        onPressed: _submitForm,
        child: Text(_isRegistering ? 'Register' : 'Login'),
      ),
    );
  }

  List<Widget> _buildInputFields() {
    return [
      if (_isRegistering) ...[
        Visibility(
            visible: _isRegistering,
            child: Column(
              children: [
                InputField(
                  hideText: false,
                  textEditingController: _usernameController,
                  label: 'Username',
                  hint: 'Enter your username',
                  maxLines: 1,
                  validatorMessage: 'Please enter your username',
                  initialText: _usernameController.text,
                ),
                SizedBox(height: 10),
              ],
            ))
      ],
      InputField(
        hideText: false,
        textEditingController: _emailController,
        label: 'Email',
        hint: 'Enter your email',
        maxLines: 1,
        validatorMessage: 'Please enter your email',
        initialText: _emailController.text,
      ),
      SizedBox(height: 10),
      InputField(
        initialText: _passwordController.text,
        textEditingController: _passwordController,
        hideText: true,
        label: 'Password',
        hint: 'Enter your password',
        maxLines: 1,
        validatorMessage: 'Please enter your password',
      ),
    ];
  }

  Widget _buildLogo() {
    return Container(
      padding: EdgeInsets.only(bottom: 20),
      child: Image.asset(
        'lib/assets/images/logo2.png',
        width: 150,
      ),
    );
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      // Check username complexity
      if (_isRegistering) {
        String? result = UsernameValidator.validate(_usernameController.text);
        if (result != null) {
          setState(() {
            _errorMessage = result;
          });
          return;
        }
      }

      // check email
      String? result = _validateEmail(_emailController.text);
      if (result != null) {
        setState(() {
          _errorMessage = result;
        });
        return;
      }

      // check password complexity
      if (_isRegistering) {
        String? passwordResult =
            PasswordValidator.validatePassword(_passwordController.text);
        if (passwordResult != null) {
          setState(() {
            _errorMessage = passwordResult;
          });
          return;
        }
      }

      if (_isRegistering) {
        try {
          FullscreenHud.of(context).show();
          await _authProvider.createUserWithEmailAndPassword(
            username: _usernameController.text,
            email: _emailController.text,
            password: _passwordController.text,
          );
          FullscreenHud.of(context).hide();

          setState(() {
            _errorMessage = '';
          });
        } on FirebaseAuthException catch (e) {
          setState(() {
            FullscreenHud.of(context).hide();
            _errorMessage = _getFriendlyErrorMessage(e.code);
          });
        }
      } else {
        try {
          FullscreenHud.of(context).show();
          await _authProvider.signInWithEmailAndPassword(
              email: _emailController.text, password: _passwordController.text);

          setState(() {
            FullscreenHud.of(context).hide();
            _errorMessage = '';
          });
        } on FirebaseAuthException catch (e) {
          setState(() {
            FullscreenHud.of(context).hide();
            _errorMessage = _getFriendlyErrorMessage(e.code);
          });
        }
      }
    }
  }

  String _getFriendlyErrorMessage(String errorCode) {
    switch (errorCode) {
      case 'invalid-credential':
        return 'Sorry, this email or password is not correct';
      case 'user-not-found':
        return 'User not found';
      case 'invalid-email':
        return 'This email address is not valid';
      case 'weak-password':
        return 'Password is too weak';
      case 'email-already-in-use':
        return 'This email is already taken';
      default:
        return 'An error occurred. Please try again later';
    }
  }

  Widget _buildWarningPanel() {
    return Container(
      margin: EdgeInsets.only(bottom: 30),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.lightBlueAccent.withAlpha(80),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline_rounded,
                color: Theme.of(context).brightness == Brightness.light
                    ? Colors.blueGrey
                    : Colors.white70,
                size: 20,
              ),
              SizedBox(width: 5),
              Text(
                'Friendly reminder',
                style: Theme.of(context).brightness == Brightness.light
                    ? headingFour.copyWith(color: Colors.blueGrey)
                    : headingFour.copyWith(color: Colors.white70),
              ),
            ],
          ),
          SizedBox(height: 5),
          Text(
            'This app is still in early development and you will without a shadow of a doubt encounter some weird bugs. If you do, please report them to us and we will fix it! Thank you :)',
          ),
        ],
      ),
    );
  }
}
