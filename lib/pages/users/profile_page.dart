import 'package:ecowaste/app/ioc/ioc_container.dart';
import 'package:ecowaste/model/user_data.dart';
import 'package:ecowaste/pages/general/fullscreen_page_template.dart';
import 'package:ecowaste/service/firebase/firebase_auth_service.dart';
import 'package:ecowaste/service/user_service.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:ecowaste/utils/date_time_formatter.dart';
import 'package:ecowaste/utils/level_manager.dart';
import 'package:ecowaste/widget/buttons/floating_back_button.dart';
import 'package:ecowaste/widget/common/fullscreen_container.dart';
import 'package:ecowaste/widget/profile/main_profile_image.dart';
import 'package:ecowaste/widget/profile/profile_background_image.dart';
import 'package:ecowaste/widget/report/report_listing.dart';
import 'package:flutter/material.dart';

import '../../service/firebase/firebase_storage_service.dart';
import '../../service/report_service.dart';
import '../../theme/light_theme.dart';
import '../../functions/notification_snackbar.dart';
import '../../widget/common/skeletonizer_template.dart';

class ProfilePage extends StatelessWidget {
  ProfilePage({super.key, required this.userId});
  final _userService = get<UserService>();
  final _reportService = get<ReportService>();
  final _authService = get<FirebaseAuthService>();
  final _storageService = get<FirebaseStorageService>();
  String userId;
  UserData user = UserData.empty();
  final double backgroundImageHeight = 300.0;
  final profileImageSize = 200.0;

  @override
  Widget build(BuildContext context) {
    _storageService.fetchUserImage(userId);

    return FullscreenPageTemplate(
      includePadding: false,
      showAppBar: false,
      body: StreamBuilder(
          stream: _userService.getUserStreamById(userId),
          builder: (context, snapshot) {
            user = snapshot.data ?? user;
            return _buildProfilePage(context, snapshot);
          }),
    );
  }

  Widget _buildProfilePage(
      BuildContext context, AsyncSnapshot<UserData?> snapshot) {
    bool isLoading = !snapshot.hasData;

    return SkeletonizerTemplate(
      isLoading: isLoading,
      animateLoad: false,
      child: _buildProfilePageBody(context),
    );
  }

  Widget _buildProfilePageBody(BuildContext context) {
    return Column(
      children: [
        _buildProfileImageHeader(),
        Container(
          padding: EdgeInsets.all(contentPadding),
          child: Column(
            children: [
              Text(user.name,
                  style: headingOne.copyWith(
                      color: Theme.of(context).appColors.nearBlack)),
              Text(_getBio(),
                  style: headingThree.copyWith(
                      color: Theme.of(context).appColors.darkGrey)),
              SizedBox(height: 5),
              _buildExp(context),
              if (userId == _authService.currentUser!.uid) ...[
                _buildActionButtons(context),
              ],
              SizedBox(height: 40),
              _buildReports(context),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReports(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Cleanup reports:',
            style: headingTwo.copyWith(
                color: Theme.of(context).appColors.nearBlack)),
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.3,
          width: double.infinity,
          child: ReportListing(
            reportStream: _reportService.getAllUserReports(user.id),
            emptyMessage: "No reported cleanups",
          ),
        ),
      ],
    );
  }

  Widget _buildProfileImageHeader() {
    return Container(
      padding: EdgeInsets.only(bottom: (profileImageSize / 2) + 20),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ProfileBackgroundImage(
              backgroundImageHeight: backgroundImageHeight, user: user),
          MainProfileImage(
            topOffset: backgroundImageHeight - profileImageSize / 2,
            user: user,
          ),
          FloatingBackButton()
        ],
      ),
    );
  }

  Widget _buildExp(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.star, color: Theme.of(context).appColors.baseGreen),
        SizedBox(width: 5),
        Text(LevelManager.getLevel(user.experiencePoints),
            style: headingThree.copyWith(
                color: Theme.of(context).appColors.baseGreen)),
        SizedBox(width: 10),
        Text('(${user.experiencePoints} EXP)',
            style: headingThree.copyWith(
                color: Theme.of(context).appColors.lightGreen)),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(top: 20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ElevatedButton.icon(
              style: ElevatedButton.styleFrom(padding: EdgeInsets.all(10)),
              onPressed: () {
                _storageService.updateProfileImage();
              },
              icon: Icon(
                Icons.image,
                color: Theme.of(context).appColors.greenishWhite,
                size: 20,
              ),
              label: Text('Change profile picture',
                  style: headingFive.copyWith(
                      color: Theme.of(context).appColors.greenishWhite))),
          SizedBox(width: 10),
          ElevatedButton.icon(
              style: ElevatedButton.styleFrom(padding: EdgeInsets.all(10)),
              onPressed: () {
                _storageService.updateProfileImage(updateBackground: true);
              },
              icon: Icon(
                Icons.image,
                color: Theme.of(context).appColors.greenishWhite,
                size: 20,
              ),
              label: Text('Change background',
                  style: headingFive.copyWith(
                      color: Theme.of(context).appColors.greenishWhite))),
        ],
      ),
    );
  }

  String _getBio() {
    if (user.bio.isNotEmpty) {
      return user.bio;
    }
    return "Registered since ${DateTimeFormatter.format(user.createdDate)}";
  }
}
