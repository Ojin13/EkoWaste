import 'package:ecowaste/enums/route_names.dart';
import 'package:ecowaste/model/article.dart';
import 'package:ecowaste/pages/users/profile_page.dart';
import 'package:ecowaste/pages/settings_page.dart';
import 'package:ecowaste/service/firebase/firebase_auth_service.dart';
import 'package:ecowaste/theme/dark_theme.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:ecowaste/widget/account_card.dart';
import 'package:ecowaste/widget/buttons/logout_button.dart';
import 'package:ecowaste/functions/pushNamedMaterialRoute.dart';
import 'package:ecowaste/widget/buttons/transparent_button.dart';
import 'package:flutter/material.dart';

import '../app/ioc/ioc_container.dart';
import 'general/fullscreen_page_template.dart';
import 'general/general_article_page.dart';

class MenuPage extends StatelessWidget {
  final _authService = get<FirebaseAuthService>();
  MenuPage({super.key});

  @override
  Widget build(BuildContext context) {
    return FullscreenPageTemplate(
      includePadding: false,
      showAppBar: false,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            children: [
              _buildMenuHeader(context),
              _buildMenuBody(context),
            ],
          ),
          Padding(padding: EdgeInsets.only(bottom: 20), child: LogoutButton())
        ],
      ),
    );
  }

  Widget _buildMenuHeader(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(top: 80, bottom: 20, left: 15, right: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
              padding: EdgeInsets.only(bottom: 20),
              child: Image.asset(
                'lib/assets/images/logo_horizontal.png',
                width: 120,
              )),
          AccountCard(),
        ],
      ),
    );
  }

  Widget _buildMenuBody(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildMenuItem(
          context,
          Icons.person,
          "Your profile",
          pushRoute(context,
              page: ProfilePage(userId: _authService.currentUser!.uid),
              name: RouteNames.profilePage.toString()),
        ),
        _buildMenuItem(
          context,
          Icons.home,
          "About this project",
          pushRoute(context,
              page: _buildAboutPage(context),
              name: RouteNames.aboutPage.toString()),
        ),
        _buildMenuItem(
          context,
          Icons.question_mark,
          "Frequently Asked Questions",
          pushRoute(context,
              page: _buildFaqPage(context),
              name: RouteNames.faqPage.toString()),
        ),
        _buildMenuItem(
          context,
          Icons.trending_up_outlined,
          "Update log",
          pushRoute(
            context,
            page: _buildUpdateLogPage(context),
            name: RouteNames.updateLogPage.toString(),
          ),
        ),
        _buildMenuItem(
          context,
          Icons.settings,
          "Settings",
          pushRoute(
            context,
            page: SettingsPage(),
            name: RouteNames.settingsPage.toString(),
          ),
        )
      ],
    );
  }

  Widget _buildMenuItem(
      BuildContext context, IconData icon, String title, Function() onTap) {
    return Column(
      children: [
        TransparentButton(
            borderRadius: false,
            onPressed: onTap,
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 5),
              child: ListTile(
                leading: _buildMenuItemIcon(
                    context, icon, EdgeInsets.symmetric(horizontal: 15)),
                trailing: _buildMenuItemIcon(context, Icons.arrow_forward_ios,
                    EdgeInsets.only(right: 15),
                    size: 18),
                title: Text(
                  title,
                  style: headingThree.copyWith(
                      color: Theme.of(context).appColors.nearBlack),
                ),
              ),
            ))
      ],
    );
  }

  Widget _buildMenuItemIcon(
      BuildContext context, IconData icon, EdgeInsetsGeometry padding,
      {double size = 30}) {
    return Padding(
      padding: padding,
      child:
          Icon(size: size, icon, color: Theme.of(context).appColors.darkGreen),
    );
  }

  Widget _buildAboutPage(BuildContext context) {
    return GeneralArticlePage(
      title: 'About this project',
      articles: [
        Article(
          title: "Why was this project created?",
          subtitle: 'Eko Waste',
          content:
              "Why not? We are all responsible for the environment and we should all do our part to keep it clean.",
          imageUrl: 'lib/assets/images/logo2.png',
        )
      ],
    );
  }

  Widget _buildUpdateLogPage(BuildContext context) {
    return GeneralArticlePage(
      title: 'Update log',
      articles: [
        Article(
          title: "Version 0.0.6",
          subtitle: '2.6. 2025',
          content:
              "Upgraded core application framework, several bug fixes and animation improvements.",
        ),
        Article(
          title: "Version 0.0.5",
          subtitle: '14.4. 2025',
          content:
              "Added dump materials. Fixed mismatching of profile pictures in the leaderboard. UI improvements.",
        ),
        Article(
          title: "Version 0.0.4",
          subtitle: '31.3. 2025',
          content: "Even more mysterious bug fixes.",
        ),
        Article(
          title: "Version 0.0.3",
          subtitle: '31.3. 2025',
          content: "A lot of mysterious bug fixes.",
        ),
        Article(
          title: "Version 0.0.2",
          subtitle: '23.3. 2025',
          content: "Several bug fixes and UI improvements.",
        ),
        Article(
          title: "Version 0.0.1",
          subtitle: '22.1. 2025',
          content:
              "The first version of the app is now available for download. Some future updates might or might not be listed here in the future.",
        )
      ],
    );
  }

  Widget _buildFaqPage(BuildContext context) {
    return GeneralArticlePage(
      title: 'Frequently Asked Questions',
      articles: [
        Article(
          title: 'How do I earn EXP?',
          subtitle: 'Question 1.',
          content:
              'You can earn EXP by reporting dumps, creating cleanup reports, assessing the reports of other users and organising events.',
        ),
        Article(
          title: 'How do I report a dump?',
          subtitle: 'Question 2.',
          content:
              'You can report a dump by taking a picture of it and sending it to the app. You can also add a description of the dump and its location.',
        ),
        Article(
          title: 'How do I create a cleanup report?',
          subtitle: 'Question 3.',
          content:
              'You can create a cleanup report by selecting a dump from the map and clicking on the "Create cleanup report" button. You can then add a description of the cleanup its location and pictures of what you cleaned.',
        ),
      ],
    );
  }
}
