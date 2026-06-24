import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../app/ioc/ioc_container.dart';
import '../../model/user_data.dart';
import '../../service/firebase/firebase_storage_service.dart';
import '../../service/image_data_service.dart';

class ProfileBackgroundImage extends StatelessWidget {
  final double backgroundImageHeight;
  final _firebaseStorage = get<FirebaseStorageService>();
  final _imageDataService = get<ImageDataService>();
  final UserData user;
  ProfileBackgroundImage(
      {super.key, this.backgroundImageHeight = 300.0, required this.user});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: backgroundImageHeight,
      width: double.infinity,
      color: Colors.red,
      child: Center(
        child: FutureBuilder(
            future: _firebaseStorage.fetchUserImage(user.id,
                fetchBackgroundImage: true),
            builder: (context, snapshot) {
              return _getCachedBackgroundPicture(snapshot.data, context);
            }),
      ),
    );
  }

  Widget _getCachedBackgroundPicture(String? imageUrl, BuildContext context) {
    if (_imageDataService.cachedImageData[user.backgroundPicture] == null &&
        imageUrl == null) {
      return _buildDefaultBackgroundImage(context);
    }

    // Check for remote image
    String? finalImageUrl = imageUrl ??
        _imageDataService.cachedImageData[user.backgroundPicture].imageUrl;
    if (finalImageUrl != null && finalImageUrl.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: finalImageUrl,
        placeholder: (context, url) => _buildDefaultBackgroundImage(context),
        errorWidget: (context, url, error) =>
            _buildDefaultBackgroundImage(context),
        width: MediaQuery.sizeOf(context).width,
        height: backgroundImageHeight,
        fit: BoxFit.cover,
        fadeInDuration: Duration(milliseconds: 0),
      );
    }

    // Check for local image
    String? localImagePath = _imageDataService
        .cachedImageData[user.backgroundPicture].imageLocalPath;
    if (localImagePath != null && localImagePath.isNotEmpty) {
      return Image.file(
        File(localImagePath),
        width: MediaQuery.sizeOf(context).width,
        height: backgroundImageHeight,
        fit: BoxFit.cover,
      );
    }

    return _buildDefaultBackgroundImage(context);
  }

  Widget _buildDefaultBackgroundImage(BuildContext context) {
    return Image.asset(
      'lib/assets/images/deep_forest.png',
      width: MediaQuery.sizeOf(context).width,
      height: backgroundImageHeight,
      fit: BoxFit.cover,
    );
  }
}
