import 'package:ecowaste/model/database_entity.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:flutter/material.dart';

import '../../app/ioc/ioc_container.dart';
import '../../model/image_data.dart';
import '../../service/firebase/firebase_storage_service.dart';
import '../../theme/light_theme.dart';
import 'image_gallery_wrapper.dart';

class ImageUploadPreview extends StatelessWidget {
  final DatabaseEntity newEntity;
  final Future<Set<String>> imageIdsFuture;
  final _firebaseStorage = get<FirebaseStorageService>();
  final Function onLocalImageAdded;
  final int massUploadLimit;
  ImageUploadPreview({
    super.key,
    required this.newEntity,
    required this.imageIdsFuture,
    required this.onLocalImageAdded,
    this.massUploadLimit = 10,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          child: ImageGalleryWrapper(
            entity: newEntity,
            imageIdsFuture: imageIdsFuture,
            textPlaceholder: "Upload your images here",
            allowFullscreenView: false,
          ),
          onTap: () async {
            if (newEntity.imageIds.isEmpty) {
              await _addNewLocalImage();
            }
          },
        ),
        if (newEntity.imageIds.length >= 1) ...[
          Row(
            children: [
              ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.all(10),
                      backgroundColor: Theme.of(context).appColors.baseGreen),
                  onPressed: newEntity.imageIds.length < massUploadLimit
                      ? () async => await _addNewLocalImage()
                      : null,
                  icon: Icon(
                    Icons.image,
                    color: Theme.of(context).appColors.greenishWhite,
                    size: 20,
                  ),
                  label: Text('Add another image',
                      style: headingFive.copyWith(
                          color: Theme.of(context).appColors.greenishWhite))),
              Padding(padding: EdgeInsets.only(left: 20)),
              Text("${newEntity.imageIds.length}/$massUploadLimit images added",
                  style: headingFive.copyWith(
                      color: Theme.of(context).appColors.darkGrey)),
            ],
          )
        ]
      ],
    );
  }

  Future<void> _addNewLocalImage() async {
    ImageData? newImageData = await _firebaseStorage.prepareImageForUpload();
    if (newImageData == null) {
      return;
    }

    DatabaseEntity entityWithNewImage =
        newEntity.assignLocalImageToEntity(newImageData, newEntity);
    onLocalImageAdded(entityWithNewImage);
  }
}
