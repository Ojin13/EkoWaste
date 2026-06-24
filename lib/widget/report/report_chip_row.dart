import 'package:ecowaste/enums/report_status.dart';
import 'package:ecowaste/theme/light_theme.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:flutter/material.dart';

import '../../model/report.dart';
import '../icon_chip.dart';

class ReportChipRow extends StatelessWidget {
  final Report report;
  final bool smallSize;

  ReportChipRow({super.key, required this.report, this.smallSize = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: smallSize ? 20 : 45,
      child: ListView(
        clipBehavior: Clip.none,
        scrollDirection: Axis.horizontal,
        children: _generateReportChips(context),
      ),
    );
  }

  List<Widget> _generateReportChips(BuildContext context) {
    List<Widget> chips = [];

    chips.add(IconChip(
      smallSize: smallSize,
      chipText: _getChipText(),
      chipIcon: _getChipIcon(context),
      customColor: _getChipColor(context),
      customContentColor: _getChipColor(context, getContentColor: true),
    ));

    if (report.isNew) {
      chips.add(IconChip(
          smallSize: smallSize,
          chipText: 'Newly added',
          chipIcon: Icon(Icons.star_rate_outlined)));
    }

    return chips;
  }

  String _getChipText() {
    if (report.status == ReportStatus.accepted) {
      return 'Cleanup confirmed';
    }

    if (report.status == ReportStatus.rejected) {
      return 'Cleanup rejected';
    }

    return 'Waiting for assessment';
  }

  Icon _getChipIcon(BuildContext context) {
    if (report.status == ReportStatus.accepted) {
      return Icon(Icons.check_circle);
    }

    if (report.status == ReportStatus.rejected) {
      return Icon(Icons.cancel, color: Theme.of(context).appColors.deleteRed);
    }

    return Icon(Icons.hourglass_bottom_sharp);
  }

  Color _getChipColor(BuildContext context, {getContentColor = false}) {
    if (getContentColor) {
      if (report.status == ReportStatus.rejected) {
        return Theme.of(context).appColors.deleteRed;
      }

      return Theme.of(context).appColors.baseGreen;
    }

    if (report.status == ReportStatus.rejected) {
      return Theme.of(context).appColors.deleteRed.withOpacity(0.2);
    }

    return Theme.of(context).appColors.chipGreen;
  }
}
