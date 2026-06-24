import 'package:ecowaste/enums/route_names.dart';
import 'package:ecowaste/pages/users/account_page.dart';
import 'package:ecowaste/service/firebase/firebase_storage_service.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:ecowaste/widget/profile_icon.dart';
import 'package:ecowaste/functions/pushNamedMaterialRoute.dart';
import 'package:ecowaste/widget/common/rounded_container.dart';
import 'package:ecowaste/widget/buttons/transparent_button.dart';
import 'package:flutter/material.dart';

import '../app/ioc/ioc_container.dart';
import '../service/firebase/firebase_auth_service.dart';
import '../service/user_service.dart';
import '../theme/dark_theme.dart';
import 'common/author_info_row.dart';

class AccountCard extends StatelessWidget {
  final _authService = get<FirebaseAuthService>();
  final _firebaseStorage = get<FirebaseStorageService>();
  AccountCard({super.key});

  @override
  Widget build(BuildContext context) {
    return RoundedContainer(
      backgroundColor: Theme.of(context).appColors.chipGreen,
      containerRadius: 10,
      child: TransparentButton(
          onPressed: pushRoute(context,
              name: RouteNames.accountPage.toString(), page: AccountPage()),
          child: Padding(
            padding: EdgeInsets.all(10),
            child: Row(
              children: [
                FutureBuilder(
                    future: _firebaseStorage
                        .fetchUserImage(_authService.currentUser!.uid),
                    builder: (BuildContext context,
                        AsyncSnapshot<String?> snapshot) {
                      return ProfileIcon(
                        authorId: _authService.currentUser!.uid,
                        allowOpenProfilePage: false,
                        imageUrl: snapshot.data,
                        size: 60,
                      );
                    }),
                Expanded(
                    child: Container(
                  height: 60,
                  padding: EdgeInsets.only(left: 10, top: 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      AuthorInfoRow(
                        authorId: _authService.currentUser!.uid,
                        prefixText: 'Hello ',
                        showPrefix: true,
                        showUserImage: false,
                        forcePrefixGap: false,
                        customTextStyle: headingTwoBold.copyWith(
                            color: Theme.of(context).appColors.nearBlack),
                      ),
                      Text("Account settings",
                          style: headingFour.copyWith(
                              color: Theme.of(context).appColors.darkGrey)),
                    ],
                  ),
                ))
              ],
            ),
          )),
    );
  }
}
