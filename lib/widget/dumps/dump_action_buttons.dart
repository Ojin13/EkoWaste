import 'package:ecowaste/enums/route_names.dart';
import 'package:ecowaste/pages/reports/new_report_page.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:ecowaste/functions/pushNamedMaterialRoute.dart';
import 'package:flutter/material.dart';
import 'package:maps_launcher/maps_launcher.dart';

import '../../model/dump.dart';
import '../../theme/light_theme.dart';

class DumpActionButtons extends StatelessWidget {
  final Dump dump;
  final bool onlyNavigation;

  const DumpActionButtons(
      {super.key, required this.dump, this.onlyNavigation = false});

  @override
  Widget build(BuildContext context) {
    return Expanded(
        child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        ElevatedButton.icon(
            style: ElevatedButton.styleFrom(padding: EdgeInsets.all(10)),
            onPressed: () {
              MapsLauncher.launchCoordinates(
                  dump.position.latitude, dump.position.longitude);
            },
            icon: Icon(
              Icons.navigation,
              color: Theme.of(context).appColors.greenishWhite,
              size: 20,
            ),
            label: Text('Navigation to ${dump.isBin ? 'bin' : 'dump'}',
                style: headingFive.copyWith(
                    color: Theme.of(context).appColors.greenishWhite))),
        if (!onlyNavigation && !dump.isBin) ...[
          ElevatedButton.icon(
              style: ElevatedButton.styleFrom(padding: EdgeInsets.all(10)),
              onPressed: pushRoute(context,
                  name: RouteNames.dumpEditPage.toString(),
                  page: NewReportPage(linkedDump: dump)),
              icon: Icon(
                Icons.recycling_outlined,
                color: Theme.of(context).appColors.greenishWhite,
                size: 20,
              ),
              label: Text('Report ${dump.isBin ? 'update' : 'cleanup'}',
                  style: headingFive.copyWith(
                      color: Theme.of(context).appColors.greenishWhite))),
        ]
      ],
    ));
  }
}
