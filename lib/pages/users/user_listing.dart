import 'package:ecowaste/pages/general/fullscreen_page_template.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:ecowaste/widget/common/author_info_row.dart';
import 'package:flutter/material.dart';
import '../../theme/light_theme.dart';

class UserListing extends StatelessWidget {
  final Stream<List<String>> userIdsStream;
  final String title;
  const UserListing(
      {super.key, required this.userIdsStream, this.title = "Users"});

  @override
  Widget build(BuildContext context) {
    return FullscreenPageTemplate(
        appBarTitle: title,
        body: StreamBuilder(
            stream: userIdsStream,
            builder: (context, snapshot) {
              return _buildListingBody(context, snapshot);
            }));
  }

  Widget _buildListingBody(
      BuildContext context, AsyncSnapshot<List<String>> userIds) {
    bool isLoading = !userIds.hasData;
    List<String> userIdsList = isLoading ? [] : userIds.data!;

    return Container(
        color: Theme.of(context).appColors.greenishWhite,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                  "${userIdsList.length} attendee${userIdsList.length == 1 ? '' : 's'}",
                  style: headingThree.copyWith(
                      color: Theme.of(context).appColors.nearBlack)),
              Divider(
                color: Theme.of(context).appColors.baseGrey,
              ),
              if (isLoading) ...[
                Center(child: CircularProgressIndicator()),
              ] else ...[
                for (String userId in userIdsList) ...[
                  AuthorInfoRow(
                    authorId: userId,
                    showUserExp: true,
                    isButton: true,
                  ),
                  SizedBox(height: 10)
                ],
              ],
            ],
          ),
        ));
  }
}
