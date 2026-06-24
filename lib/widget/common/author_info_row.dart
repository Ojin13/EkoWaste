import 'package:ecowaste/enums/route_names.dart';
import 'package:ecowaste/pages/users/profile_page.dart';
import 'package:ecowaste/service/user_service.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:ecowaste/widget/profile_icon.dart';
import 'package:ecowaste/functions/pushNamedMaterialRoute.dart';
import 'package:ecowaste/widget/buttons/transparent_button.dart';
import 'package:flutter/material.dart';

import '../../app/ioc/ioc_container.dart';
import '../../model/user_data.dart';
import '../../service/firebase/firebase_storage_service.dart';
import '../../theme/light_theme.dart';

class AuthorInfoRow extends StatelessWidget {
  final FirebaseStorageService _firebaseStorage = get<FirebaseStorageService>();
  final UserService _userService = get<UserService>();
  final String authorId;
  final String? optionalDateInfo;
  final String? authorInfoPrefix;
  final bool showUserExp;
  final bool showPrefix;
  final String? prefixText;
  final bool showUserImage;
  final bool addVerticalMargin;
  final Color? customColor;
  final bool smallUserIcon;
  final bool bigUserIcon;
  final bool isButton;
  final openInRootNavigator;
  final TextStyle? customTextStyle;
  final bool forcePrefixGap;
  final bool forcePrefixSize;

  AuthorInfoRow(
      {super.key,
      required this.authorId,
      this.optionalDateInfo,
      this.authorInfoPrefix,
      this.customColor,
      this.showUserExp = false,
      this.showUserImage = true,
      this.addVerticalMargin = true,
      this.smallUserIcon = false,
      this.bigUserIcon = false,
      this.showPrefix = false,
      this.prefixText,
      this.isButton = false,
      this.openInRootNavigator = true,
      this.customTextStyle,
      this.forcePrefixGap = true,
      this.forcePrefixSize = false});

  @override
  Widget build(BuildContext context) {
    return isButton
        ? TransparentButton(
            onPressed: pushRoute(context,
                name: RouteNames.profilePage.toString(),
                root: openInRootNavigator,
                page: ProfilePage(userId: authorId)),
            child: _buildBody(context))
        : _buildBody(context);
  }

  Widget _buildBody(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: addVerticalMargin ? 4 : 0),
      child: Row(
        children: [
          if (showPrefix) ...[
            SizedBox(
              width: forcePrefixSize ? 25 : null,
              child: Column(
                children: [
                  Text(prefixText ?? '',
                      style: customTextStyle ??
                          headingThree.copyWith(
                              color: customColor ??
                                  Theme.of(context).appColors.nearBlack)),
                  if (forcePrefixGap) ...[
                    SizedBox(width: 6),
                  ]
                ],
              ),
            )
          ],
          if (showUserImage) ...[
            FutureBuilder(
                key: ValueKey("user_image_$authorId"),
                future: _firebaseStorage.fetchUserImage(authorId),
                builder:
                    (BuildContext context, AsyncSnapshot<String?> snapshot) {
                  return ProfileIcon(
                    authorId: authorId,
                    allowOpenProfilePage: !isButton,
                    imageUrl: snapshot.data,
                    size: _getIconSize(),
                    borderColor: smallUserIcon
                        ? Theme.of(context).appColors.greenishWhite
                        : Theme.of(context).appColors.baseGreen,
                    borderWidth: 3,
                  );
                }),
          ],
          Expanded(
              child: Container(
                  margin: EdgeInsets.symmetric(
                      horizontal: showUserImage ? (bigUserIcon ? 12 : 6) : 0),
                  child: StreamBuilder(
                    stream: _userService.getUserStreamById(authorId),
                    builder: (BuildContext context,
                        AsyncSnapshot<UserData?> snapshot) {
                      if (showUserExp) {
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                                softWrap: false,
                                _getCachedAuthorName(snapshot),
                                style: _getTextStyle(context),
                              ),
                            ),
                            _buildUserExpInfo(snapshot, context),
                          ],
                        );
                      }

                      return Text(
                          maxLines: 1,
                          softWrap: false,
                          _getCachedAuthorName(snapshot),
                          style: _getTextStyle(context),
                          overflow: TextOverflow.ellipsis);
                    },
                  ))),
        ],
      ),
    );
  }

  String _getOptionalDateText() {
    if (optionalDateInfo == null || optionalDateInfo!.isEmpty) {
      return '';
    }

    return 'on $optionalDateInfo';
  }

  String _getAuthorInfoPrefix() {
    if (authorInfoPrefix == null || authorInfoPrefix!.isEmpty) {
      return '';
    }

    return '$authorInfoPrefix';
  }

  String _getCachedAuthorName(AsyncSnapshot<UserData?> snapshot) {
    // If data fully loaded
    if (snapshot.data != null) {
      return '${_getAuthorInfoPrefix()}${snapshot.data!.name} ${_getOptionalDateText()}';
    }

    // If data is still loading but we have cached data
    var cachedData = _userService.getUserInfoById(uuid: authorId);
    if (cachedData != null) {
      return '${_getAuthorInfoPrefix()}${cachedData.name} ${_getOptionalDateText()}';
    }

    if (snapshot.hasError) {
      return '${_getAuthorInfoPrefix()} someone who deleted their account';
    }

    return _getAuthorInfoPrefix();
  }

  Widget _buildUserExpInfo(
      AsyncSnapshot<UserData?> snapshot, BuildContext context) {
    String result = "";
    // If data fully loaded
    if (snapshot.data != null) {
      result = '${snapshot.data} EXP';
    }

    // If data is still loading but we have cached data
    var cachedData = _userService.getUserInfoById(uuid: authorId);
    if (cachedData != null) {
      result = '${cachedData.experiencePoints} EXP';
    }

    return Text(result,
        style: headingFour.copyWith(
            color: Theme.of(context).appColors.lightGreen));
  }

  double _getIconSize() {
    if (smallUserIcon) {
      return 25;
    }

    if (bigUserIcon) {
      return 50;
    }

    return 28;
  }

  TextStyle _getTextStyle(BuildContext context) {
    if (customTextStyle != null) {
      return customTextStyle!;
    }

    if (bigUserIcon) {
      return headingThree.copyWith(
          color: customColor ?? Theme.of(context).appColors.darkGrey);
    }

    if (smallUserIcon) {
      return headingSix.copyWith(
          color: customColor ?? Theme.of(context).appColors.darkGrey);
    }

    return headingFour.copyWith(
        color: customColor ?? Theme.of(context).appColors.darkGrey);
  }
}
