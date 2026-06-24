import 'package:cached_network_image/cached_network_image.dart';
import 'package:ecowaste/model/database_entity.dart';
import 'package:flutter/material.dart';

import '../../app/ioc/ioc_container.dart';
import '../../enums/entity_types.dart';
import '../../service/firebase/firebase_storage_service.dart';
import '../../service/image_data_service.dart';

class EntityPreviewImage extends StatelessWidget {
  final DatabaseEntity entity;
  final EntityTypes entityType;
  final _firebaseStorage = get<FirebaseStorageService>();
  final _imageDataService = get<ImageDataService>();
  final double width;
  final double height;
  final int transitionDuration;
  EntityPreviewImage({
    super.key,
    required this.entity,
    required this.entityType,
    required this.width,
    required this.height,
    this.transitionDuration = 200,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _firebaseStorage.fetchEntityImages(
          entity: entity, entityType: entityType),
      builder: (BuildContext context, AsyncSnapshot<Set<String>> snapshot) {
        return _getCachedEntityImage(entity);
      },
    );
  }

  Widget _getCachedEntityImage(DatabaseEntity entity) {
    if (entity.imageIds.isEmpty) {
      return _getDefaultImage();
    }

    if (_imageDataService.cachedImageData[entity.imageIds.first] == null ||
        _imageDataService.cachedImageData[entity.imageIds.first].imageUrl ==
            null) {
      return _getDefaultImage();
    }

    return CachedNetworkImage(
      imageUrl:
          _imageDataService.cachedImageData[entity.imageIds.first].imageUrl,
      placeholder: (context, url) => _getDefaultImage(),
      errorWidget: (context, url, error) => _getDefaultImage(),
      width: width,
      height: height,
      fit: BoxFit.cover,
      fadeInDuration: Duration(milliseconds: transitionDuration),
    );
  }

  Widget _getDefaultImage() {
    return Image.asset(
      _getDefaultImagePathByEntityType(),
      width: width,
      height: height,
      fit: BoxFit.cover,
    );
  }

  String _getDefaultImagePathByEntityType() {
    switch (entityType) {
      case EntityTypes.dump:
        return 'lib/assets/images/logo.png';
      case EntityTypes.event:
        return 'lib/assets/images/cleaning_forest.jpg';
      default:
        return 'lib/assets/images/logo.png';
    }
  }
}
