import 'package:ecowaste/enums/entity_types.dart';
import 'package:ecowaste/enums/report_status.dart';
import 'package:ecowaste/theme/light_theme.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:ecowaste/utils/date_time_formatter.dart';
import 'package:ecowaste/widget/common/author_info_row.dart';
import 'package:ecowaste/widget/common/entity_card.dart';
import 'package:ecowaste/widget/report/report_listing.dart';
import 'package:flutter/material.dart';

import '../../app/ioc/ioc_container.dart';
import '../../model/dump.dart';
import '../../model/report.dart';
import '../../service/report_service.dart';

class ReportTabBar extends StatelessWidget {
  final Dump reportedDump;
  final _reportService = get<ReportService>();
  ReportTabBar({super.key, required this.reportedDump});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          TabBar(
            tabs: [
              Tab(text: 'Waiting reports'),
              Tab(text: 'Confirmed reports'),
            ],
            labelColor: Theme.of(context).appColors.baseGreen,
            unselectedLabelColor: Theme.of(context).appColors.baseGreen,
            indicatorColor: Theme.of(context).appColors.baseGreen,
          ),
          _buildReportListView(),
        ],
      ),
    );
  }

  Widget _buildReportListView() {
    return SizedBox(
      height: 300,
      child: TabBarView(
        children: [
          Container(
            margin: EdgeInsets.only(top: 10),
            child: _buildReportCards(
                desiredStatus: ReportStatus.waiting,
                emptyMessage:
                    "No waiting ${reportedDump.isBin ? 'update' : 'cleanup'} reports"),
          ),
          Container(
            margin: EdgeInsets.only(top: 10),
            child: _buildReportCards(
                emptyMessage:
                    "No confirmed ${reportedDump.isBin ? 'update' : 'cleanup'} reports"),
          ),
        ],
      ),
    );
  }

  Widget _buildReportCards(
      {ReportStatus? desiredStatus, required String emptyMessage}) {
    return ReportListing(
        emptyMessage: emptyMessage,
        reportStream: _reportService.getDumpReports(
          reportedDump,
          status: desiredStatus,
          includeWaiting: false,
        ));
  }
}
