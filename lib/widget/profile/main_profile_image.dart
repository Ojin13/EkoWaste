import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:ecowaste/model/user_data.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:flutter/material.dart';

import '../../app/ioc/ioc_container.dart';
import '../../service/firebase/firebase_storage_service.dart';
import '../../service/image_data_service.dart';
import '../../theme/light_theme.dart';
import '../common/rounded_container.dart';

class MainProfileImage extends StatelessWidget {
  final double profileImageRadius;
  final double borderWith;
  final double profileImageSize;
  final double topOffset;
  final UserData user;
  final _firebaseStorage = get<FirebaseStorageService>();
  final _imageDataService = get<ImageDataService>();
  MainProfileImage({
    super.key,
    required this.user,
    this.profileImageSize = 200,
    this.topOffset = 0,
    this.profileImageRadius = 50,
    this.borderWith = 10,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
        top: topOffset,
        child: FutureBuilder(
            future: _firebaseStorage.fetchUserImage(user.id),
            builder: (context, snapshot) {
              return Container(
                  width: MediaQuery.of(context).size.width,
                  alignment: Alignment.center,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      RoundedContainer(
                          containerRadius: profileImageRadius + 3,
                          child: Container(
                            color: Theme.of(context).appColors.greenishWhite,
                            width: profileImageSize + borderWith,
                            height: profileImageSize + borderWith,
                          )),
                      RoundedContainer(
                        containerRadius: profileImageRadius,
                        child: _getCachedProfilePicture(snapshot.data),
                      ),
                    ],
                  ));
            }));
  }

  Widget _getCachedProfilePicture(String? imageUrl) {
    if (_imageDataService.cachedImageData[user.profilePicture] == null &&
        imageUrl == null) {
      return _buildDefaultProfileImage();
    }

    // Check for remote image
    String? finalImageUrl = imageUrl ??
        _imageDataService.cachedImageData[user.profilePicture].imageUrl;
    if (finalImageUrl != null && finalImageUrl.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: finalImageUrl,
        placeholder: (context, url) => _buildDefaultProfileImage(),
        errorWidget: (context, url, error) => _buildDefaultProfileImage(),
        width: profileImageSize,
        height: profileImageSize,
        fit: BoxFit.cover,
        fadeInDuration: Duration(milliseconds: 0),
      );
    }

    // Check for local image
    String? localImagePath =
        _imageDataService.cachedImageData[user.profilePicture].imageLocalPath;
    if (localImagePath != null && localImagePath.isNotEmpty) {
      return Image.file(
        File(localImagePath),
        width: profileImageSize,
        height: profileImageSize,
        fit: BoxFit.cover,
      );
    }

    return _buildDefaultProfileImage();
  }

  Widget _buildDefaultProfileImage() {
    return Image.asset(
      'lib/assets/images/logo.png',
      width: profileImageSize,
      height: profileImageSize,
      fit: BoxFit.cover,
    );
  }
}
