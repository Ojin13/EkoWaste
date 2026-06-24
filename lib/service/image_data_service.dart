import 'dart:typed_data';
import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rxdart/rxdart.dart';

import '../model/image_data.dart';
import 'firebase/firebase_firestore_service.dart';

const _collectionName = 'image_data';

class ImageDataService {
  // Since we want to store extra information about the images, like the generated URL, we cant use
  // the firebase stream directly. Instead we store a local copy of the fetched image data in a map
  // which prevent duplicate fetches and allows us to store the generated URL.
  final _cachedImageDataSubject =
      BehaviorSubject<Map<String, ImageData>>.seeded({});
  get cachedImageData => _cachedImageDataSubject.value;
  Stream<Map<String, ImageData>> getCachedImageDataStream() {
    return _cachedImageDataSubject.stream;
  }

  final FirestoreService<ImageData> _firestoreService =
      FirestoreService<ImageData>(
    collectionName: _collectionName,
    fromJson: (json) => ImageData.fromJson(json),
    toJson: (imageData) => imageData.toJson(),
  );

  void cacheImageData(ImageData imageData) {
    final imageDataMap = _cachedImageDataSubject.value;
    imageDataMap[imageData.id] = imageData;
    _cachedImageDataSubject.add(imageDataMap);
  }

  void updateImageData(ImageData updatedImageData) {
    final imageDataMap = _cachedImageDataSubject.value;
    imageDataMap[updatedImageData.id] = updatedImageData;
    _cachedImageDataSubject.add(imageDataMap);
  }

  Future<void> fetchImageDataByIds(Set<String> ids) async {
    if (ids.isEmpty) {
      return;
    }

    List<ImageData> requestedImageData =
        await _firestoreService.getDocumentsByIds(ids);

    for (ImageData imageData in requestedImageData) {
      if (!_cachedImageDataSubject.value.containsKey(imageData.id)) {
        cacheImageData(imageData);
      }
    }
  }

  List<ImageData> getCachedImageDataByIds(Set<String> ids) {
    List<ImageData> imageData = [];
    final imageDataMap = _cachedImageDataSubject.value;
    for (String id in ids) {
      if (imageDataMap.containsKey(id)) {
        imageData.add(imageDataMap[id]!);
      }
    }
    return imageData;
  }

  Future<void> createImageDataDocument(ImageData newImage) {
    return _firestoreService.addDocument(newImage, newImage.id);
  }

  Future<void> deleteImageDataDocument(String id) {
    return _firestoreService.deleteDocumentById(id);
  }

  void setCachedImageUrl(String id, String imageUrl) {
    final imageDataMap = _cachedImageDataSubject.value;
    imageDataMap[id] = imageDataMap[id]!.copyWith(imageUrl: imageUrl);
    _cachedImageDataSubject.add(imageDataMap);
  }

  bool areImagesLoaded(Set<String> ids) {
    final imageDataMap = _cachedImageDataSubject.value;
    for (String id in ids) {
      if (!imageDataMap.containsKey(id)) {
        return false;
      } else {
        if (imageDataMap[id]!.imageUrl == null &&
            imageDataMap[id]!.imageLocalPath == null) {
          return false;
        }
      }
    }

    return true;
  }
}
