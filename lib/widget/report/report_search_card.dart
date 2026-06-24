import 'package:ecowaste/theme/theme_extension.dart';
import 'package:ecowaste/widget/common/rounded_container.dart';
import 'package:ecowaste/widget/buttons/transparent_button.dart';
import 'package:flutter/material.dart';

import '../../model/report.dart';
import '../../theme/light_theme.dart';

class ReportSearchCard extends StatelessWidget {
  final Report report;

  const ReportSearchCard({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    return TransparentButton(
        onPressed: () {},
        child: Card(
          margin: EdgeInsets.symmetric(vertical: 5),
          color: Theme.of(context).appColors.chipGreen,
          child: ListTile(
            leading: Container(
                margin: EdgeInsets.only(left: 10),
                child: RoundedContainer(
                  containerRadius: 10,
                  child: Image.asset(
                    'lib/assets/images/logo.png',
                    fit: BoxFit.cover,
                  ),
                )),
            title: Row(
              children: [
                Text(
                  'By ${report.createdByUser}',
                  style: headingFive.copyWith(
                      color: Theme.of(context).appColors.baseGreen),
                ),
                SizedBox(width: 10),
                Text(
                  '26.11. 2024',
                  style: headingFive.copyWith(
                      color: Theme.of(context).appColors.darkGrey),
                ),
              ],
            ),
            subtitle: Text(
              'We brought few cyber trucks and burned this place to the ground. No dump here anymore.',
              style: headingSixLight.copyWith(
                  color: Theme.of(context).appColors.nearBlack),
            ),
            trailing: Container(
              margin: EdgeInsets.only(right: 10),
              child: Icon(
                Icons.arrow_forward_ios_rounded,
                color: Theme.of(context).appColors.baseGreen.withOpacity(0.75),
              ),
            ),
          ),
        ));
  }
}
