import 'package:ecowaste/model/database_entity.dart';
import 'package:flutter/material.dart';
import 'image_gallery.dart';

class ImageGalleryWrapper extends StatelessWidget {
  final DatabaseEntity entity;
  final String textPlaceholder;
  final bool allowFullscreenView;
  final Future<Set<String>> imageIdsFuture;
  final Set<String>? customPlaceholderImageIds;
  final double galleryMargin;
  final bool roundedImages;
  final bool allowImageSpacing;
  final bool snapScroll;
  final double imageHeight;
  final bool fullWidthImages;
  final bool useImageForEmptyGallery;

  const ImageGalleryWrapper({
    super.key,
    required this.entity,
    required this.imageIdsFuture,
    this.customPlaceholderImageIds,
    this.textPlaceholder = 'No images',
    this.allowFullscreenView = true,
    this.galleryMargin = 10,
    this.roundedImages = true,
    this.allowImageSpacing = true,
    this.snapScroll = false,
    this.imageHeight = galleryHeight,
    this.fullWidthImages = false,
    this.useImageForEmptyGallery = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: galleryMargin),
      child: FutureBuilder(
        future: imageIdsFuture,
        builder: (BuildContext context, AsyncSnapshot<Set<String>> snapshot) {
          return ImageGallery(
            imageIds: getImageIds(snapshot),
            isLoading: snapshot.connectionState == ConnectionState.waiting,
            textPlaceholder: textPlaceholder,
            allowFullscreenView: allowFullscreenView,
            roundedImages: roundedImages,
            allowImageSpacing: allowImageSpacing,
            snapScroll: snapScroll,
            imageHeight: imageHeight,
            fullWidthImages: fullWidthImages,
            useImageForEmptyGallery: useImageForEmptyGallery,
          );
        },
      ),
    );
  }

  Set<String> getImageIds(AsyncSnapshot<Set<String>> snapshot) {
    if (snapshot.hasData) {
      return snapshot.data ?? customPlaceholderImageIds ?? entity.imageIds;
    } else {
      return customPlaceholderImageIds ?? entity.imageIds;
    }
  }
}
