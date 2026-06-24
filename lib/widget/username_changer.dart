import 'package:ecowaste/utils/username_validator.dart';
import 'package:ecowaste/functions/notification_snackbar.dart';
import 'package:flutter/material.dart';

import '../app/ioc/ioc_container.dart';
import '../model/user_data.dart';
import '../service/firebase/firebase_auth_service.dart';
import '../service/user_service.dart';
import 'common/error_message.dart';
import 'input_field.dart';

class UsernameChanger extends StatefulWidget {
  final String userId;
  const UsernameChanger({super.key, required this.userId});
  @override
  _UsernameChangerState createState() => _UsernameChangerState();
}

class _UsernameChangerState extends State<UsernameChanger> {
  final _authService = get<FirebaseAuthService>();
  final _userService = get<UserService>();
  final _usernameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String _errorMessage = '';

  UserData userData = UserData.empty();

  @override
  void initState() {
    super.initState();
    _userService
        .getUserStreamById(_authService.currentUser!.uid)
        .listen((user) {
      if (user != null) {
        userData = user;
        _usernameController.text = user.name;
      }
    });
  }

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InputField(
            textEditingController: _usernameController,
            initialText: _getInitialText(),
            hint: 'How would you like to be called?',
            label: '',
            onChanged: (value) {
              userData = userData.copyWith(name: value);
            },
            allowEmptyValue: false,
            maxLines: 1,
            validatorMessage: 'Your username cannot be empty',
          ),
          SizedBox(height: 10),
          if (_errorMessage.isNotEmpty) ...[
            ErrorMessage(errorMessage: _errorMessage),
          ],
          SizedBox(height: 10),
          ElevatedButton(
            onPressed: _submitForm,
            child: Text('Update username'),
          )
        ],
      ),
    );
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      // Validate username complexity
      String? result = UsernameValidator.validate(_usernameController.text);

      if (result != null) {
        setState(() {
          _errorMessage = result;
        });
        return;
      }

      setState(() {
        _errorMessage = '';
      });

      showSnackBar(context, "Username updated successfully!");
      _userService.updateCachedUserData(userData);
      await _authService.updateUsername(_usernameController.text);
      await _userService.updateUserDocument(userData);
    }
  }

  String _getInitialText() {
    if (userData.name == '') {
      UserData? cachedUserData =
          _userService.getUserInfoById(uuid: widget.userId);

      print("userId: ${widget.userId}");

      if (cachedUserData != null) {
        return cachedUserData.name;
      }
    }

    return userData.name;
  }
}
