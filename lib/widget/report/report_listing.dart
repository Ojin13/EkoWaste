import 'package:ecowaste/theme/theme_extension.dart';
import 'package:flutter/material.dart';

import '../../app/ioc/ioc_container.dart';
import '../../enums/entity_types.dart';
import '../../model/report.dart';
import '../../service/report_service.dart';
import '../../theme/light_theme.dart';
import '../../utils/date_time_formatter.dart';
import '../common/author_info_row.dart';
import '../common/entity_card.dart';

class ReportListing extends StatelessWidget {
  final _reportService = get<ReportService>();
  final Stream<List<Report>> reportStream;
  final String emptyMessage;

  ReportListing({
    super.key,
    required this.reportStream,
    this.emptyMessage = 'No cleanup reports',
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
        stream: reportStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          List<Report> dumpReports = snapshot.data!;

          if (dumpReports.isEmpty) {
            return Center(
                child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.info_outline,
                    color: Theme.of(context).appColors.darkGreen),
                SizedBox(width: 5),
                Text(emptyMessage,
                    style: headingThree.copyWith(
                        color: Theme.of(context).appColors.darkGreen))
              ],
            ));
          }

          return ListView.builder(
            padding: EdgeInsets.symmetric(vertical: 10),
            physics: ClampingScrollPhysics(),
            itemCount: dumpReports.length,
            itemBuilder: (context, index) {
              return Padding(
                  padding: EdgeInsets.only(bottom: 6),
                  child: EntityCard(
                    smallImage: true,
                    backgroundColor: Theme.of(context).appColors.chipGreen,
                    currentEntityStream: _reportService
                        .getReportStreamById(dumpReports[index].id),
                    entityType: EntityTypes.report,
                    customContent: _buildCardBody(dumpReports[index], context),
                  ));
            },
          );
        });
  }

  List<Widget> _buildCardBody(Report report, BuildContext context) {
    return [
      Row(
        children: [
          Flexible(
              child: AuthorInfoRow(
            authorId: report.createdByUser,
            showUserImage: false,
            authorInfoPrefix: "by ",
            customColor: Theme.of(context).appColors.darkGreen,
            addVerticalMargin: false,
          )),
          SizedBox(width: 5),
          Text(
            DateTimeFormatter.format(report.createdDate),
            style: headingFive.copyWith(
                color: Theme.of(context).appColors.darkGrey),
          )
        ],
      ),
      Text(
        report.description,
        style:
            headingSix.copyWith(color: Theme.of(context).appColors.nearBlack),
        overflow: TextOverflow.ellipsis,
        maxLines: 2,
      ),
    ];
  }
}
