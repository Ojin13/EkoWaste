import 'package:ecowaste/enums/report_status.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:flutter/material.dart';

import '../../theme/light_theme.dart';

class ReportActionButtons extends StatelessWidget {
  final Function(ReportStatus) onReportStatusUpdate;
  const ReportActionButtons({super.key, required this.onReportStatusUpdate});

  @override
  Widget build(BuildContext context) {
    return Expanded(
        child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        ElevatedButton.icon(
            style: ElevatedButton.styleFrom(padding: EdgeInsets.all(10)),
            onPressed: () {
              onReportStatusUpdate(ReportStatus.accepted);
            },
            icon: Icon(
              Icons.check_circle,
              color: Theme.of(context).appColors.greenishWhite,
              size: 20,
            ),
            label: Text('Accept report',
                style: headingFive.copyWith(
                    color: Theme.of(context).appColors.greenishWhite))),
        ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
                padding: EdgeInsets.all(10),
                backgroundColor: Theme.of(context).appColors.deleteRed),
            onPressed: () {
              onReportStatusUpdate(ReportStatus.rejected);
            },
            icon: Icon(
              Icons.cancel,
              color: Theme.of(context).appColors.greenishWhite,
              size: 20,
            ),
            label: Text('Reject report',
                style: headingFive.copyWith(
                    color: Theme.of(context).appColors.greenishWhite))),
      ],
    ));
  }
}
