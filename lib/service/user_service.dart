import 'package:ecowaste/service/firebase/firebase_firestore_service.dart';
import '../app/ioc/ioc_container.dart';
import '../model/user_data.dart';
import 'firebase/firebase_auth_service.dart';

const _collectionName = 'users';

class UserService {
  final Map<String, UserData> _cachedUserData = {};

  final FirestoreService<UserData> _firestoreService =
      FirestoreService<UserData>(
    collectionName: _collectionName,
    fromJson: (json) => UserData.fromJson(json),
    toJson: (user) => user.toJson(),
  );

  Stream<List<UserData>> get usersStream =>
      _firestoreService.observeDocuments();

  UserService() {
    usersStream.listen((users) {
      for (UserData user in users) {
        _cachedUserData[user.id] = user;
      }
    });
  }

  Future<void> createUserDocument(UserData user) {
    return _firestoreService.addDocument(user, user.id);
  }

  Future<void> updateUserDocument(UserData user) {
    return _firestoreService.updateDocumentById(user, user.id);
  }

  Future<void> deleteUserDocument(String userId) {
    return _firestoreService.deleteDocumentById(userId);
  }

  Stream<UserData?> getUserStreamById(String userId) {
    if (userId.isEmpty) {
      return Stream.value(UserData.empty());
    }
    return _firestoreService.observeDocument(userId);
  }

  void addExperiencePoints(String userId, int experiencePoints) async {
    // Check if the user exists
    final user = await getUserStreamById(userId).first;
    int newExp = experiencePoints;

    if (user != null) {
      newExp = user.experiencePoints + experiencePoints;
      UserData updatedUser = user.copyWith(experiencePoints: newExp);
      // Update the user document
      updateUserDocument(updatedUser);
    } else {
      UserData newUser = UserData.empty()
          .copyWith(id: userId, experiencePoints: experiencePoints);
      createUserDocument(newUser);
    }
  }

  void updateUserPicture(String newPictureId, String userId,
      {bool isBackgroundPicture = false}) async {
    final user = await getUserStreamById(userId).first;

    if (user != null) {
      UserData updatedUser;

      if (isBackgroundPicture) {
        updatedUser = user.copyWith(backgroundPicture: newPictureId);
        updateUserDocument(updatedUser);
      } else {
        updatedUser = user.copyWith(profilePicture: newPictureId);
      }

      updateUserDocument(updatedUser);
    }
  }

  List<UserData> sortUsersByExperience(List<UserData> users) {
    users.sort((a, b) => b.experiencePoints.compareTo(a.experiencePoints));
    return users;
  }

  String getUserRank(List<UserData> users, String userId) {
    users = sortUsersByExperience(users);
    int rank = users.indexWhere((element) => element.id == userId) + 1;
    return rank.toString();
  }

  UserData? getUserInfoById({required String uuid}) {
    return _cachedUserData[uuid];
  }

  void updateCachedUserData(UserData user) {
    _cachedUserData[user.id] = user;
  }
}
