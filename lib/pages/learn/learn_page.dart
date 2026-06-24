import 'package:ecowaste/pages/general/fullscreen_page_template.dart';
import 'package:ecowaste/service/material_info_service.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:ecowaste/widget/material_cards_listing.dart';
import 'package:flutter/material.dart';

import '../../app/ioc/ioc_container.dart';
import '../../theme/light_theme.dart';

class LearnPage extends StatelessWidget {
  final _materialInfoService = get<MaterialInfoService>();
  LearnPage({super.key});

  @override
  Widget build(BuildContext context) {
    return FullscreenPageTemplate(
      body: _buildLearnPageBody(context),
      appBarTitle: 'Learn about ecology',
    );
  }

  Widget _buildLearnPageBody(BuildContext context) {
    return Column(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLearnPageHeader(context),
            SizedBox(height: 20),
            MaterialCardsListing(),
          ],
        ),
      ],
    );
  }

  Widget _buildLearnPageHeader(BuildContext context) {
    return Text(
        'Learn about different attributes of materials to better understand what you might find out there on the dumps. Please be aware about the danger of some materials and stay safe.',
        style:
            headingFour.copyWith(color: Theme.of(context).appColors.darkGrey));
  }
}
