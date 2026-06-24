import 'package:cached_network_image/cached_network_image.dart';
import 'package:ecowaste/enums/route_names.dart';
import 'package:ecowaste/theme/light_theme.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:ecowaste/functions/pushNamedMaterialRoute.dart';
import 'package:ecowaste/widget/common/rounded_container.dart';
import 'package:flutter/material.dart';

import '../app/ioc/ioc_container.dart';
import '../pages/users/profile_page.dart';
import '../service/image_data_service.dart';
import '../service/user_service.dart';

class ProfileIcon extends StatelessWidget {
  final String authorId;
  final String? imageUrl;
  final double size;
  final bool useDefaultImage;
  final Color? borderColor;
  final double borderWidth;
  final bool allowOpenProfilePage;
  final _imageDataService = get<ImageDataService>();
  final _userService = get<UserService>();

  ProfileIcon(
      {super.key,
      required this.authorId,
      this.imageUrl,
      this.size = 45,
      this.useDefaultImage = false,
      this.borderColor,
      this.borderWidth = 2,
      this.allowOpenProfilePage = true});

  @override
  Widget build(BuildContext context) {
    return Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
              color: borderColor ?? Theme.of(context).appColors.baseGreen,
              width: borderWidth),
        ),
        width: size,
        height: size,
        child: Center(
          // Use Center to position the SizedBox correctly
          child: SizedBox(
              width: size - ((size / 100) * 20),
              height: size - ((size / 100) * 20),
              child: GestureDetector(
                onTap: () {
                  if (allowOpenProfilePage) {
                    _openUserPage(context)();
                  }
                },
                child: StreamBuilder(
                    stream: _userService.getUserStreamById(authorId),
                    builder: (context, snapshot) {
                      return RoundedContainer(
                        containerRadius: 360,
                        child: useDefaultImage
                            ? _getDefaultImage()
                            : _getCachedProfilePicture(),
                      );
                    }),
              )),
        ));
  }

  Widget _getDefaultImage() {
    return Image.asset(
      'lib/assets/images/logo.png',
      key: ValueKey("default_image_$authorId"),
    );
  }

  Widget _getCachedProfilePicture() {
    if (_imageDataService.cachedImageData[authorId] == null &&
        imageUrl == null) {
      return _getDefaultImage();
    }

    String finalImageUrl =
        imageUrl ?? _imageDataService.cachedImageData[authorId].imageUrl;

    if (finalImageUrl.isNotEmpty) {
      return CachedNetworkImage(
        key: ValueKey("user_image_$authorId"),
        imageUrl: finalImageUrl,
        placeholder: (context, url) => _getDefaultImage(),
        errorWidget: (context, url, error) => _getDefaultImage(),
        fit: BoxFit.cover,
        fadeInDuration: Duration(milliseconds: 200),
      );
    }

    return _getDefaultImage();
  }

  Function _openUserPage(BuildContext context) {
    return () {
      pushRoute(
        context,
        name: RouteNames.profilePage.toString(),
        root: true,
        page: ProfilePage(userId: authorId),
      );
    };
  }
}
