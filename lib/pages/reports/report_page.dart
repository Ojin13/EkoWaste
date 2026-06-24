import 'package:ecowaste/enums/report_status.dart';
import 'package:ecowaste/model/report.dart';
import 'package:ecowaste/pages/general/fullscreen_page_template.dart';
import 'package:ecowaste/pages/reports/new_report_page.dart';
import 'package:ecowaste/service/report_service.dart';
import 'package:ecowaste/service/user_service.dart';
import 'package:ecowaste/theme/light_theme.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:ecowaste/widget/common/bottom_action_panel.dart';
import 'package:ecowaste/widget/buttons/report_action_buttons.dart';
import 'package:ecowaste/widget/report/report_assessment.dart';
import 'package:ecowaste/widget/common/skeletonizer_template.dart';
import 'package:flutter/material.dart';
import '../../app/ioc/ioc_container.dart';
import '../../enums/entity_types.dart';
import '../../enums/route_names.dart';
import '../../model/dump.dart';
import '../../service/dump_service.dart';
import '../../service/firebase/firebase_auth_service.dart';
import '../../service/firebase/firebase_storage_service.dart';
import '../../utils/date_time_formatter.dart';
import '../../widget/common/author_info_row.dart';
import '../../widget/buttons/edit_button.dart';
import '../../widget/images/image_gallery_wrapper.dart';
import '../../widget/linked_dump_panel.dart';
import '../../functions/notification_snackbar.dart';
import '../../functions/pushNamedMaterialRoute.dart';
import '../../widget/report/report_chip_row.dart';

class ReportPage extends StatelessWidget {
  final _reportService = get<ReportService>();
  final _firebaseAuthService = get<FirebaseAuthService>();
  final _dumpService = get<DumpService>();
  final _firebaseStorage = get<FirebaseStorageService>();
  final _userService = get<UserService>();
  Report report;
  ReportPage({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    return FullscreenPageTemplate(
      includePadding: false,
      includeBottomMenu: true,
      bottomActionMenu: _buildActionButtons(context),
      appBarActions: _buildAppBarActions(context, report),
      body: StreamBuilder(
          stream: _reportService.getReportStreamById(report.id),
          builder: (context, snapshot) {
            report = snapshot.data ?? report;
            return _buildReportPage(context, snapshot);
          }),
    );
  }

  Widget _buildReportPage(
      BuildContext context, AsyncSnapshot<Report?> snapshot) {
    bool isLoading = !snapshot.hasData;

    return SkeletonizerTemplate(
        isLoading: isLoading,
        animateLoad: false,
        child: Stack(
          children: [
            _buildReportPageBody(context),
            // _buildActionButtons(context),
          ],
        ));
  }

  List<Widget> _buildAppBarActions(BuildContext context, Report report) {
    if (report.createdByUser == _firebaseAuthService.currentUser!.uid) {
      return [_buildEditButton(context)];
    }

    return [];
  }

  Widget _buildEditButton(BuildContext context) {
    return EditButton(
        onPressed: pushRoute(context,
            root: true,
            name: RouteNames.dumpListView.toString(),
            page: FutureBuilder(
                future: _getLinkedDump(),
                builder: (context, snapshot) {
                  return NewReportPage(
                    linkedDump: snapshot.data ?? Dump.empty(),
                    existingReport: report,
                  );
                })));
  }

  Widget _buildReportPageBody(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        top: contentPadding,
        left: contentPadding,
        right: contentPadding,
        bottom: contentPadding + bottomMenuHeight,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ..._buildHeader(context),
          AuthorInfoRow(
            authorId: report.createdByUser,
            authorInfoPrefix: 'by: ',
            optionalDateInfo: DateTimeFormatter.format(report.createdDate),
          ),
          ReportChipRow(report: report, smallSize: false),
          _buildReportDescription(context),
          ..._buildReportGallery(context),
          LinkedDumpPanel(
            heading: 'Cleaned dump:',
            currentDumpId: report.dumpId,
            allowDumpSelection: false,
            showOptionalIndicator: true,
            showArrow: false,
            allowTap: false,
          ),
          FutureBuilder(
              future: _getLinkedDump(),
              builder: (context, snapshot) {
                return ReportAssessment(
                  linkedDump: snapshot.data ?? Dump.empty(),
                  report: report,
                  onReportUpdate: (Report updatedReport, bool isEditing) {
                    report = updatedReport;

                    if (isEditing) {
                      _reportService.updateReportDocument(report);
                    }
                  },
                );
              }),
        ],
      ),
    );
  }

  String _getHeaderTitle() {
    if (report.status == ReportStatus.waiting) {
      return 'Waiting cleanup report';
    }

    return 'Cleanup report';
  }

  Future<Dump> _getLinkedDump() async {
    final linkedDump =
        await _dumpService.getDumpStreamById(report.dumpId).first;
    return linkedDump!;
  }

  Widget _buildReportDescription(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Cleanup description:',
              style: headingFour.copyWith(
                  color: Theme.of(context).appColors.nearBlack)),
          Text(report.description,
              style: headingFour.copyWith(
                  color: Theme.of(context).appColors.darkGrey)),
        ],
      ),
    );
  }

  List<Widget> _buildHeader(BuildContext context) {
    return [
      FutureBuilder(
          future: _getLinkedDump(),
          builder: (context, snapshot) {
            return Text(
                'Cleanup of ${snapshot.hasData ? snapshot.data!.name : ""}',
                style: headingFive.copyWith(
                    color: Theme.of(context).appColors.darkGreen));
          }),
      Row(
        children: [
          Text(_getHeaderTitle(),
              style: headingOneBold.copyWith(
                  color: Theme.of(context).appColors.nearBlack)),
          SizedBox(width: 10),
          Icon(Icons.cleaning_services_rounded,
              color: Theme.of(context).appColors.darkGreen),
        ],
      )
    ];
  }

  List<Widget> _buildReportGallery(BuildContext context) {
    return [
      SizedBox(height: 20),
      Text('Photo documentation:',
          style: headingFour.copyWith(
              color: Theme.of(context).appColors.nearBlack)),
      ImageGalleryWrapper(
          entity: report,
          galleryMargin: 5,
          imageIdsFuture: _firebaseStorage.fetchEntityImages(
              entity: report, entityType: EntityTypes.report)),
    ];
  }

  Widget _buildActionButtons(BuildContext context) {
    if (!canAssessReport) {
      return Container();
    }

    return BottomActionPanel(
        backgroundColor: Theme.of(context).appColors.chipGreen,
        children: [
          ReportActionButtons(onReportStatusUpdate: (status) async {
            int reward = await getCleanupReward(status);
            report = report.copyWith(
              status: status,
              assessmentDate: DateTime.now(),
              reviewerId: _firebaseAuthService.currentUser!.uid,
              reward: reward,
            );

            // Update the report document
            _reportService.updateReportDocument(report);

            // Add EXP to the user that assessed the report
            const int pointsForAssessment = 15;
            _userService.addExperiencePoints(
                _firebaseAuthService.currentUser!.uid, pointsForAssessment);

            // Add EXP to the user that created the report
            _userService.addExperiencePoints(report.createdByUser, reward);

            showSnackBar(context, "Report status updated!");
          })
        ]);
  }

  bool get canAssessReport {
    return report.status == ReportStatus.waiting &&
        _firebaseAuthService.currentUser!.uid != report.createdByUser;
  }

  Future<int> getCleanupReward(ReportStatus status) async {
    if (status == ReportStatus.accepted) {
      Dump linkedDump = await _getLinkedDump();
      return _reportService.getReportReward(
          linkedDump, report.assessedCleanupScope);
    }

    return 0;
  }
}
