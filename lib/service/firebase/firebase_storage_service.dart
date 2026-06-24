import 'dart:io';
import 'package:ecowaste/app/ioc/ioc_container.dart';
import 'package:ecowaste/model/database_entity.dart';
import 'package:ecowaste/model/image_data.dart';
import 'package:ecowaste/utils/image_compressor.dart';
import 'package:ecowaste/service/image_data_service.dart';
import 'package:ecowaste/service/user_service.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../../enums/entity_types.dart';
import '../../model/dump.dart';
import 'firebase_auth_service.dart';

class FirebaseStorageService {
  final _firebaseAuth = get<FirebaseAuthService>();
  final _firebaseStorage = FirebaseStorage.instanceFor(
      bucket: 'gs://ecowaste-3d738.firebasestorage.app');
  final _imageDataService = get<ImageDataService>();
  final _userService = get<UserService>();

  Future<ImageData?> prepareImageForUpload() async {
    final newImageId = Uuid().v4();
    final compressedImageFile = await selectAndCompressImage();
    if (compressedImageFile == null) {
      return null;
    }

    ImageData newImageData =
        _createImageDataFromLocalFile(compressedImageFile, newImageId);
    _imageDataService.cacheImageData(newImageData);

    return newImageData;
  }

  Future<void> massUploadImages(
      DatabaseEntity entity, EntityTypes entityType) async {
    final images = _imageDataService.getCachedImageDataByIds(entity.imageIds);
    for (ImageData image in images) {
      // Check if the image is already uploaded (in case we are editing an entity, some images might
      // be already uploaded and we want to upload only the new ones)
      if (image.imageUrl != null || image.imageLocalPath == null) {
        continue;
      }

      final filePath =
          '${getImagePathByEntityType(entityType)}/${entity.id}/${image.id}';
      final compressedImageFile = File(image.imageLocalPath!);

      // Upload to Firebase Storage
      uploadImage(filePath, compressedImageFile);

      // Store image metadata in Firestore
      _imageDataService.createImageDataDocument(image);
      print('${image.id} Image uploaded');
    }
  }

  ImageData _createImageDataFromLocalFile(
      File compressedImageFile, String imageId) {
    return ImageData(
        imageLocalPath: compressedImageFile.path,
        id: imageId,
        uploadedByUser: _firebaseAuth.currentUser!.uid,
        uploadedDate: DateTime.now());
  }

  Future<void> updateProfileImage({bool updateBackground = false}) async {
    final ImageData? newProfilePicture = await prepareImageForUpload();
    if (newProfilePicture == null) {
      return;
    }

    final corePath =
        '/images/users/${_firebaseAuth.currentUser!.uid}/${updateBackground ? "backgroundPicture" : "profilePicture"}/';
    final filePath = '$corePath${newProfilePicture.id}';

    // Delete old profile picture
    await deleteImagesOnPath(corePath);

    // Upload new profile picture
    await uploadImage(filePath, File(newProfilePicture.imageLocalPath!));

    // Update user profile picture in Firestore
    _userService.updateUserPicture(
        newProfilePicture.id, _firebaseAuth.currentUser!.uid,
        isBackgroundPicture: updateBackground);
  }

  Future<Set<String>> fetchEntityImages(
      {required DatabaseEntity entity, required EntityTypes entityType}) async {
    await _imageDataService.fetchImageDataByIds(entity.imageIds);

    // Fetch the images from the storage
    final ListResult images = await _firebaseStorage
        .ref('${getImagePathByEntityType(entityType)}/${entity.id}/')
        .listAll();

    // Load url of new images into the image data service
    await loadImageUrlsToImageDataService(images);
    return entity.imageIds;
  }

  Future<void> fetchUserImages(String userId) async {
    // Fetch profile picture
    final ListResult profilePicture = await _firebaseStorage
        .ref(
            '${getImagePathByEntityType(EntityTypes.user)}/$userId/profilePicture/')
        .listAll();
    // Fetch background picture
    final ListResult backgroundPicture = await _firebaseStorage
        .ref(
            '${getImagePathByEntityType(EntityTypes.user)}/$userId/backgroundPicture/')
        .listAll();

    await loadImageUrlsToImageDataService(profilePicture);
    await loadImageUrlsToImageDataService(backgroundPicture);
  }

  String getImagePathByEntityType(EntityTypes entityType) {
    switch (entityType) {
      case EntityTypes.dump:
        return 'images/dumps';
      case EntityTypes.report:
        return 'images/reports';
      case EntityTypes.event:
        return 'images/events';
      case EntityTypes.user:
        return 'images/users';
      default:
        return '';
    }
  }

  Future<void> loadImageUrlsToImageDataService(ListResult imageEntities) async {
    for (var i = 0; i < imageEntities.items.length; i++) {
      final imageId = imageEntities.items[i].name;

      if (_imageDataService.cachedImageData.containsKey(imageId)) {
        if (_imageDataService.cachedImageData[imageId].imageUrl == null) {
          final imageUrl = await imageEntities.items[i].getDownloadURL();
          _imageDataService.setCachedImageUrl(imageId, imageUrl);
        }
      } else {
        // This happens if the uploaded image is not tracked in the firestore for some reason (upload issue etc)
        // This is just fallback to avoid error.
        final imageUrl = await imageEntities.items[i].getDownloadURL();
        _imageDataService.updateImageData(ImageData(
            id: imageId,
            uploadedByUser: _firebaseAuth.currentUser!.uid,
            uploadedDate: DateTime.now(),
            imageUrl: imageUrl));
      }
    }
  }

  Future<String?> fetchUserImage(String userId,
      {bool fetchBackgroundImage = false}) async {
    String imagePath = fetchBackgroundImage
        ? 'images/users/$userId/backgroundPicture/'
        : 'images/users/$userId/profilePicture/';

    final ListResult result = await _firebaseStorage.ref(imagePath).listAll();

    if (result.items.isEmpty) {
      return null;
    }

    final imageUrl = await result.items.first.getDownloadURL();
    ImageData imageData = ImageData(
        id: result.items.first.name,
        uploadedByUser: userId,
        uploadedDate: DateTime.now(),
        imageUrl: imageUrl);
    _imageDataService.updateImageData(imageData);

    if (!fetchBackgroundImage) {
      _imageDataService.updateImageData(
          imageData.copyWith(id: _firebaseAuth.currentUser!.uid));
    }

    return imageUrl;
  }

  Future<void> deleteImagesByUrl({required List<String> imageUrls}) async {
    await Future.wait(imageUrls
        .map((String url) => _firebaseStorage.refFromURL(url).delete()));
  }

  Future<File?> selectAndCompressImage() async {
    final image = await ImagePicker().pickImage(source: ImageSource.gallery);

    if (image == null) {
      return null;
    }

    final compressedIImageBytes =
        await ImageCompressor.compressFile(File(image.path));
    if (compressedIImageBytes == null) {
      return null;
    }

    File compressedImageFile = File(image.path)
      ..writeAsBytesSync(compressedIImageBytes);
    return compressedImageFile;
  }

  Future<void> uploadImage(String filePath, File image) async {
    try {
      _firebaseStorage.ref(filePath).putFile(image);
    } catch (e) {
      print(e);
    }
  }

  Future<void> deleteImagesOnPath(String path) async {
    final ListResult result = await _firebaseStorage.ref(path).listAll();
    await Future.wait(result.items.map((Reference ref) => ref.delete()));
  }
}
