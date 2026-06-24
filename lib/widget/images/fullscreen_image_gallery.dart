import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:ecowaste/model/image_data.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:ecowaste/utils/date_time_formatter.dart';
import 'package:ecowaste/widget/common/author_info_row.dart';
import 'package:flutter/material.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';

class GalleryPhotoViewWrapper extends StatefulWidget {
  GalleryPhotoViewWrapper({
    this.loadingBuilder,
    this.backgroundDecoration,
    this.minScale,
    this.maxScale,
    this.initialIndex = 0,
    required this.galleryItems,
    this.scrollDirection = Axis.horizontal,
  }) : pageController = PageController(initialPage: initialIndex);

  final LoadingBuilder? loadingBuilder;
  final BoxDecoration? backgroundDecoration;
  final dynamic minScale;
  final dynamic maxScale;
  final int initialIndex;
  final PageController pageController;
  final List<ImageData> galleryItems;
  final Axis scrollDirection;

  @override
  State<StatefulWidget> createState() {
    return _GalleryPhotoViewWrapperState();
  }
}

class _GalleryPhotoViewWrapperState extends State<GalleryPhotoViewWrapper> {
  late int currentIndex = widget.initialIndex;

  void onPageChanged(int index) {
    setState(() {
      currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: widget.backgroundDecoration,
        constraints: BoxConstraints.expand(
          height: MediaQuery.of(context).size.height,
        ),
        child: Stack(
          alignment: Alignment.bottomRight,
          children: <Widget>[
            PhotoViewGallery.builder(
              scrollPhysics: const BouncingScrollPhysics(),
              builder: _buildItem,
              itemCount: widget.galleryItems.length,
              loadingBuilder: widget.loadingBuilder,
              backgroundDecoration: widget.backgroundDecoration,
              pageController: widget.pageController,
              onPageChanged: onPageChanged,
              scrollDirection: widget.scrollDirection,
            ),
            Container(
              color: Theme.of(context).appColors.baseBlack.withOpacity(0.75),
              padding: const EdgeInsets.all(20.0),
              child: AuthorInfoRow(
                  authorId: widget.galleryItems[currentIndex].uploadedByUser,
                  authorInfoPrefix: "Uploaded by ",
                  customColor: Theme.of(context).appColors.baseWhite,
                  optionalDateInfo: DateTimeFormatter.format(
                      widget.galleryItems[currentIndex].uploadedDate)),
            )
          ],
        ),
      ),
    );
  }

  PhotoViewGalleryPageOptions _buildItem(BuildContext context, int index) {
    final ImageData item = widget.galleryItems[index];
    return PhotoViewGalleryPageOptions(
      imageProvider: _getImageProvider(item),
      initialScale: PhotoViewComputedScale.contained,
      minScale: PhotoViewComputedScale.contained * (0.5 + index / 10),
      maxScale: PhotoViewComputedScale.covered * 4.1,
      heroAttributes: PhotoViewHeroAttributes(tag: item.id),
      onTapDown: (context, details, controllerValue) {
        Navigator.pop(context);
      },
    );
  }

  ImageProvider _getImageProvider(ImageData item) {
    if (item.imageUrl != null) {
      return CachedNetworkImageProvider(item.imageUrl!);
    }

    return FileImage(File(item.imageLocalPath!));
  }
}
