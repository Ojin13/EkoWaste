/*
TODO later:
https://medium.com/blocship/integrate-apple-sign-in-on-android-using-flutter-bf5d61c85332

Container(
  child: SignInWithAppleButton(
    onPressed: () async {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      print(credential);

    },
  )
),
 */
