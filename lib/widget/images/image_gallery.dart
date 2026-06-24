import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:ecowaste/app/ioc/ioc_container.dart';
import 'package:ecowaste/model/image_data.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:ecowaste/widget/common/rounded_container.dart';
import 'package:flutter/material.dart';

import '../../service/image_data_service.dart';
import 'fullscreen_image_gallery.dart';

const galleryRadius = 12.0;
const galleryHeight = 200.0;

class ImageGallery extends StatefulWidget {
  final Set<String> imageIds;
  final bool isLoading;
  final String textPlaceholder;
  final bool allowFullscreenView;
  final bool roundedImages;
  final bool allowImageSpacing;
  final bool snapScroll;
  final double imageHeight;
  final bool fullWidthImages;
  final bool useImageForEmptyGallery;
  ImageGallery({
    super.key,
    this.imageIds = const {},
    this.isLoading = false,
    this.textPlaceholder = 'No images',
    this.allowFullscreenView = true,
    this.roundedImages = true,
    this.allowImageSpacing = true,
    this.snapScroll = false,
    this.imageHeight = galleryHeight,
    this.fullWidthImages = false,
    this.useImageForEmptyGallery = false,
  });

  @override
  _ImageGalleryState createState() => _ImageGalleryState();
}

class _ImageGalleryState extends State<ImageGallery> {
  final PageController _pageController = PageController();
  final _imageDataService = get<ImageDataService>();
  int _currentIndex = 0;

  @override
  void initState() {
    _pageController.addListener(() {
      setState(() {
        _currentIndex = _pageController.page!.round();
      });
    });
    super.initState();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.imageHeight,
      width: double.infinity,
      child: widget.imageIds.isEmpty ||
              !_imageDataService.areImagesLoaded(widget.imageIds)
          ? _buildEmptyGallery(context)
          : _buildImageGallery(context),
    );
  }

  Widget _buildImageGallery(BuildContext context) {
    return StreamBuilder<Map<String, ImageData>>(
      stream: _imageDataService.getCachedImageDataStream(),
      builder: (context, images) {
        if (widget.imageIds.length == 1) {
          return _buildImage(context, widget.imageIds.first);
        }

        return Stack(
          children: [
            if (widget.fullWidthImages) ...[
              PageView.builder(
                controller: _pageController,
                itemCount: widget.imageIds.length,
                itemBuilder: (context, index) {
                  return _buildImage(context, widget.imageIds.elementAt(index));
                },
              ),
            ] else ...[
              ListView.builder(
                clipBehavior: Clip.none,
                scrollDirection: Axis.horizontal,
                physics: widget.snapScroll
                    ? PageScrollPhysics()
                    : AlwaysScrollableScrollPhysics(),
                itemCount: widget.imageIds.length,
                itemBuilder: (context, index) {
                  return _buildImage(context, widget.imageIds.elementAt(index));
                },
              ),
            ],
            if (widget.imageIds.length > 1 && widget.fullWidthImages) ...[
              Positioned(
                bottom: 10,
                left: 0,
                right: 0,
                child: _buildBulletNavigation(context),
              )
            ]
          ],
        );
      },
    );
  }

  Widget _buildImage(BuildContext context, String imageId) {
    ImageData? imageData = _imageDataService.cachedImageData[imageId];

    if (imageData == null) {
      return _buildEmptyGallery(context);
    }

    return Container(
        margin: EdgeInsets.only(right: widget.allowImageSpacing ? 5 : 0),
        decoration: BoxDecoration(
          border:
              Border.all(color: Theme.of(context).appColors.baseGrey, width: 1),
          borderRadius: BorderRadius.circular(galleryRadius),
        ),
        child: RoundedContainer(
            containerRadius: widget.roundedImages ? galleryRadius : 0,
            child: widget.allowFullscreenView
                ? GestureDetector(
                    onTap: () => open(
                        context, widget.imageIds.toList().indexOf(imageId)),
                    child: _buildHeroImageWidget(context, imageId, imageData))
                : _buildHeroImageWidget(context, imageId, imageData)));
  }

  Widget _buildHeroImageWidget(
      BuildContext context, String imageId, ImageData imageData) {
    return Hero(
        tag: _imageDataService.cachedImageData[imageId].id,
        child: _getGalleryImageWidget(context, imageData, imageId));
  }

  Widget _getGalleryImageWidget(
      BuildContext context, ImageData imageData, String imageId) {
    if (imageData.imageLocalPath != null) {
      return Image.file(
        File(imageData.imageLocalPath!),
        width: widget.fullWidthImages
            ? MediaQuery.sizeOf(context).width
            : galleryHeight,
        height: widget.imageHeight,
        fit: BoxFit.cover,
      );
    } else {
      return CachedNetworkImage(
        imageUrl: _imageDataService.cachedImageData[imageId].imageUrl,
        placeholder: (context, url) => _buildImagePlaceholder(),
        errorWidget: (context, url, error) => _buildImagePlaceholder(),
        width: widget.fullWidthImages
            ? MediaQuery.sizeOf(context).width
            : galleryHeight,
        height: widget.imageHeight,
        fit: BoxFit.cover,
        fadeInDuration: Duration(milliseconds: 200),
      );
    }
  }

  Widget _buildEmptyGallery(BuildContext context) {
    if (widget.useImageForEmptyGallery) {
      return Image.asset('lib/assets/images/cleaning_forest.jpg',
          width: MediaQuery.sizeOf(context).width,
          height: widget.imageHeight,
          fit: BoxFit.cover);
    }

    return Container(
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(galleryRadius),
          color: Theme.of(context).appColors.darkGrey.withOpacity(0.15)),
      child: DottedBorder(
        color: Theme.of(context).appColors.darkGrey,
        dashPattern: [8, 4],
        strokeWidth: 2,
        borderType: BorderType.RRect,
        radius: Radius.circular(galleryRadius),
        child: Center(
            child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: !widget.isLoading && widget.imageIds.isEmpty
              ? [
                  Icon(Icons.add_a_photo,
                      color: Theme.of(context).appColors.darkGrey, size: 40),
                  Padding(padding: EdgeInsets.only(top: 10.0)),
                  Text(widget.textPlaceholder,
                      style: TextStyle(
                          color: Theme.of(context).appColors.darkGrey)),
                ]
              : [CircularProgressIndicator()],
        )),
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return Center(
      child: SizedBox(
          height: galleryHeight / 3,
          width: galleryHeight / 3,
          child: CircularProgressIndicator()),
    );
  }

  void open(BuildContext context, final int index) {
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => GalleryPhotoViewWrapper(
                  galleryItems: _imageDataService
                      .getCachedImageDataByIds(widget.imageIds),
                  backgroundDecoration: BoxDecoration(
                    color: Colors.black,
                  ),
                  initialIndex: index,
                  scrollDirection: Axis.horizontal,
                )));
  }

  Widget _buildBulletNavigation(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: widget.imageIds.map((imageId) {
        final index = widget.imageIds.toList().indexOf(imageId);
        return GestureDetector(
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 5),
            height: 7,
            width: 7,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _currentIndex == index
                  ? Theme.of(context).appColors.lightGreen
                  : Theme.of(context).appColors.greenishWhite.withOpacity(0.9),
            ),
          ),
          onTap: () => _pageController.animateToPage(index,
              duration: Duration(milliseconds: 300), curve: Curves.easeInOut),
        );
      }).toList(),
    );
  }
}
