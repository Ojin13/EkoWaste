import 'package:ecowaste/enums/report_status.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:ecowaste/utils/date_time_formatter.dart';
import 'package:ecowaste/widget/common/author_info_row.dart';
import 'package:ecowaste/widget/buttons/transparent_button.dart';
import 'package:flutter/material.dart';

import '../../app/ioc/ioc_container.dart';
import '../../model/dump.dart';
import '../../model/report.dart';
import '../../service/firebase/firebase_auth_service.dart';
import '../../service/report_service.dart';
import '../../theme/light_theme.dart';
import '../fancy_slider.dart';
import '../icon_chip.dart';
import '../input_field.dart';

class ReportAssessment extends StatefulWidget {
  final Function(Report, bool) onReportUpdate;
  final Report report;
  final Dump linkedDump;

  const ReportAssessment({
    super.key,
    required this.report,
    required this.onReportUpdate,
    required this.linkedDump,
  });

  @override
  _ReportAssessmentState createState() => _ReportAssessmentState();
}

class _ReportAssessmentState extends State<ReportAssessment> {
  final _firebaseAuthService = get<FirebaseAuthService>();
  final _reportService = get<ReportService>();
  final _reviewerMessageController = TextEditingController();
  late ReportStatus statusBeforeEditing;
  Report report = Report.empty();

  @override
  void initState() {
    super.initState();
    _reviewerMessageController.text = widget.report.reportAssessment ?? '';
    report = widget.report;
    statusBeforeEditing = report.status;
  }

  @override
  void dispose() {
    _reviewerMessageController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant ReportAssessment oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Detect external changes in report status (when bottom action buttons are used)
    if (oldWidget.report.status != widget.report.status) {
      setState(() {
        report = widget.report;
        statusBeforeEditing = widget.report.status;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: EdgeInsets.only(top: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Divider(
              color: Theme.of(context).appColors.baseGrey,
              thickness: 1,
            ),
            _buildAssessmentHeader(),
            _buildAssessmentBody(),
          ],
        ));
  }

  Widget _buildAssessmentHeader() {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Row(
            children: [
              Icon(Icons.star, color: Theme.of(context).appColors.darkGreen),
              SizedBox(width: 5),
              Text('Report assessment:',
                  style: headingFour.copyWith(
                      color: Theme.of(context).appColors.nearBlack)),
            ],
          ),
          Spacer(),
          _getReportStatusChip(),
        ],
      ),
    );
  }

  Widget _buildAssessmentBody() {
    // Waiting
    if (report.status == ReportStatus.waiting ||
        report.status == ReportStatus.editing) {
      if (report.createdByUser == _firebaseAuthService.currentUser!.uid) {
        return Text(
            "You can't assess your own report. We will notify you when someone completes the assessment. In the meantime you can assess reports of other uses.",
            style: headingFive.copyWith(
                color: Theme.of(context).appColors.darkGrey));
      } else {
        return _buildReportAssessmentInput();
      }
    }

    // Accepted or Rejected
    return _buildFinishedReportInfo();
  }

  Widget _getReportStatusChip() {
    if (report.status == ReportStatus.rejected) {
      return IconChip(
        chipIcon: Icon(Icons.cancel),
        chipText: "Cleanup rejected",
        customColor: Theme.of(context).appColors.deleteRed.withOpacity(0.2),
        customContentColor: Theme.of(context).appColors.deleteRed,
        smallSize: true,
      );
    }

    if (report.status == ReportStatus.accepted) {
      return IconChip(
        chipIcon: Icon(Icons.check),
        chipText: "Cleanup accepted",
        smallSize: true,
      );
    }

    if (report.status == ReportStatus.editing) {
      return IconChip(
        chipIcon: Icon(Icons.edit),
        chipText: "Editing ...",
        smallSize: true,
      );
    }

    return IconChip(
      chipIcon: Icon(Icons.hourglass_bottom_sharp),
      chipText: "Waiting",
      smallSize: true,
    );
  }

  List<Widget> _buildEditButton() {
    if (report.reviewerId == _firebaseAuthService.currentUser!.uid) {
      return [
        Padding(
          padding: EdgeInsets.only(bottom: 20),
          child: ElevatedButton.icon(
            onPressed: () {
              setState(() {
                Report updatedReport = report.copyWith(
                  status: ReportStatus.editing,
                );

                report = updatedReport;
              });
            },
            style:
                ElevatedButton.styleFrom(visualDensity: VisualDensity.compact),
            icon: Icon(Icons.edit,
                color: Theme.of(context).appColors.greenishWhite, size: 20),
            label: Text('Edit your message',
                style: headingFive.copyWith(
                    color: Theme.of(context).appColors.greenishWhite)),
          ),
        )
      ];
    }

    return [];
  }

  Widget _buildFinishedReportInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(report.reportAssessment!,
            style: headingFive.copyWith(
                color: Theme.of(context).appColors.darkGrey)),
        SizedBox(height: 10),
        Row(
          children: [
            Text('Cleanup scope:',
                style: headingSix.copyWith(
                    color: Theme.of(context).appColors.nearBlack)),
            SizedBox(width: 10),
            Text(
              '${_reportService.cleanupScopeLabels[report.assessedCleanupScope - 1]} (${report.assessedCleanupScope}/${_reportService.cleanupScopeLabels.length})',
              style: headingSix.copyWith(
                  color: Theme.of(context).appColors.darkGreen),
            )
          ],
        ),
        Row(
          children: [
            Text('Reward:',
                style: headingSix.copyWith(
                    color: Theme.of(context).appColors.nearBlack)),
            SizedBox(width: 10),
            Text(
              '${report.reward} EXP',
              style: headingSix.copyWith(
                  color: Theme.of(context).appColors.darkGreen),
            )
          ],
        ),
        SizedBox(height: 10),
        AuthorInfoRow(
          authorId: report.reviewerId!,
          authorInfoPrefix: "Assessed by ",
          smallUserIcon: true,
          optionalDateInfo: DateTimeFormatter.format(report.assessmentDate!),
        ),
        ..._buildEditButton(),
      ],
    );
  }

  Widget _buildReportAssessmentInput() {
    return Container(
        padding: EdgeInsets.only(top: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InputField(
              textEditingController: _reviewerMessageController,
              initialText: report.reportAssessment ?? '',
              hint:
                  'Write your reasoning for accepting or rejecting the cleanup report. This message will be visible to all users ...',
              label: '',
              onChanged: (value) {
                // Edited report should not be continuously updated as it can be canceled
                if (report.status == ReportStatus.editing) {
                  return;
                }

                Report updatedReport = report.copyWith(
                  reportAssessment: value,
                );

                report = updatedReport;

                widget.onReportUpdate(updatedReport, false);
              },
              allowEmptyValue: false,
              maxLines: 5,
              validatorMessage: 'Please enter a reason of your assessment',
            ),
            if (report.status == ReportStatus.waiting) _buildAssessmentReward(),
            if (report.status == ReportStatus.editing)
              ..._builUpdateReportButtons(),
          ],
        ));
  }

  List<Widget> _builUpdateReportButtons() {
    return [
      SizedBox(height: 10),
      Padding(
          padding: EdgeInsets.only(bottom: 20),
          child: Row(
            children: [
              ElevatedButton.icon(
                onPressed: () {
                  Report updatedReport = report.copyWith(
                    reportAssessment: _reviewerMessageController.text,
                    status: statusBeforeEditing,
                  );

                  widget.onReportUpdate(updatedReport, true);

                  setState(() {
                    report = updatedReport;
                  });
                },
                style: ElevatedButton.styleFrom(
                    visualDensity: VisualDensity.compact),
                icon: Icon(Icons.check,
                    color: Theme.of(context).appColors.greenishWhite, size: 20),
                label: Text('Update report message',
                    style: headingFive.copyWith(
                        color: Theme.of(context).appColors.greenishWhite)),
              ),
              SizedBox(width: 15),
              TransparentButton(
                  onPressed: () {
                    Report updatedReport = report.copyWith(
                      status: statusBeforeEditing,
                    );

                    setState(() {
                      report = updatedReport;
                    });
                  },
                  child: Text('Cancel',
                      style: headingFive.copyWith(
                          color: Theme.of(context).appColors.darkGrey)))
            ],
          ))
    ];
  }

  Widget _buildAssessmentReward() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 20),
        Text('Cleanup scope:',
            style: headingFour.copyWith(
                color: Theme.of(context).appColors.nearBlack)),
        SizedBox(height: 5),
        Text(
            'What is the scope of this cleanup? The dump size, terrain difficulty and your answer will determine the reward for this report.',
            style: headingFour.copyWith(
                color: Theme.of(context).appColors.darkGrey)),
        SizedBox(height: 10),
        Text(
            'Extra large means near removal of the dump, small cleanup means just grabbing few things, etc... ',
            style: headingSix.copyWith(
                color: Theme.of(context).appColors.darkGrey)),
        SizedBox(height: 20),
        FancySlider(
          min: 1,
          max: 4,
          divisions: 3,
          initialValue: 1,
          showOnlyMinMax: false,
          onChanged: (value) {
            setState(() {
              print(value);
              Report updatedReport = report.copyWith(
                assessedCleanupScope: value.toInt(),
              );

              report = updatedReport;
              widget.onReportUpdate(updatedReport, false);
            });
          },
          labels: _reportService.cleanupScopeLabels,
          icons: [
            Icons.cleaning_services_rounded,
            Icons.cleaning_services_rounded,
            Icons.cleaning_services_rounded,
            Icons.cleaning_services_rounded
          ],
        ),
        SizedBox(height: 20),
      ],
    );
  }
}
