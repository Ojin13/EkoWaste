import 'package:ecowaste/service/firebase/firebase_auth_service.dart';
import 'package:ecowaste/service/firebase/firebase_storage_service.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:ecowaste/widget/profile_icon.dart';
import 'package:flutter/material.dart';
import '../app/ioc/ioc_container.dart';
import '../theme/light_theme.dart';

class UserIconStack extends StatelessWidget {
  final Stream<List<String>> userIdsStream;
  final _firebaseStorage = get<FirebaseStorageService>();
  UserIconStack({super.key, required this.userIdsStream});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: userIdsStream,
      builder: (context, AsyncSnapshot<List<String>> snapshot) {
        return _buildStackBody(context, snapshot);
      },
    );
  }

  Widget _buildStackBody(
      BuildContext context, AsyncSnapshot<List<String>> snapshot) {
    bool isLoading = !snapshot.hasData;
    List<String> userIdsList = isLoading ? [] : snapshot.data!;

    const firstIconSize = 38.0;
    const secondIconSize = 34.0;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
            left: 25,
            top: 3,
            child: FutureBuilder(
                future: _firebaseStorage.fetchUserImage(
                    userIdsList.length > 1 ? userIdsList[1] : ""),
                builder:
                    (BuildContext context, AsyncSnapshot<String?> snapshot) {
                  return ProfileIcon(
                    imageUrl: snapshot.data,
                    useDefaultImage: userIdsList.length < 2,
                    authorId: userIdsList.length >= 2 ? userIdsList[1] : "",
                    borderWidth: 0,
                    borderColor: Theme.of(context).appColors.greenishWhite,
                    size: secondIconSize,
                  );
                })),
        FutureBuilder(
            future: _firebaseStorage
                .fetchUserImage(userIdsList.isNotEmpty ? userIdsList[0] : ""),
            builder: (BuildContext context, AsyncSnapshot<String?> snapshot) {
              return ProfileIcon(
                  imageUrl: snapshot.data,
                  useDefaultImage: userIdsList.isEmpty,
                  authorId: userIdsList.isNotEmpty ? userIdsList[0] : "",
                  borderColor: Theme.of(context).appColors.greenishWhite,
                  borderWidth: 3,
                  size: firstIconSize);
            }),
      ],
    );
  }
}
