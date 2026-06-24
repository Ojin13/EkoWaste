class UsernameValidator {
  static String? validate(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your username';
    }

    if (value.length < 3) {
      return 'Username must be at least 3 characters long.';
    }

    if (value.length > 15) {
      return 'Max length of username is 15 characters.';
    }

    return null;
  }
}
