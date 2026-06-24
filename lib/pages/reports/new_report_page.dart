import 'package:ecowaste/enums/route_names.dart';
import 'package:ecowaste/functions/pushNamedMaterialRoute.dart';
import 'package:ecowaste/pages/general/fullscreen_page_template.dart';
import 'package:ecowaste/theme/light_theme.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:ecowaste/widget/common/author_info_row.dart';
import 'package:ecowaste/widget/common/bottom_action_panel.dart';
import 'package:ecowaste/widget/buttons/close_icon.dart';
import 'package:ecowaste/widget/images/image_upload_preview.dart';
import 'package:ecowaste/widget/input_field.dart';
import 'package:ecowaste/widget/report/report_chip_row.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../../app/ioc/ioc_container.dart';
import '../../enums/entity_types.dart';
import '../../enums/report_status.dart';
import '../../enums/snackbar_types.dart';
import '../../model/dump.dart';
import '../../model/report.dart';
import '../../service/dump_service.dart';
import '../../service/firebase/firebase_auth_service.dart';
import '../../service/firebase/firebase_storage_service.dart';
import '../../service/report_service.dart';
import '../../functions/confirmation_dialog.dart';
import '../../widget/location_list_tiles.dart';
import '../../functions/notification_snackbar.dart';

class NewReportPage extends StatefulWidget {
  final Dump linkedDump;
  final Report? existingReport;
  final Function? onSubmit;
  const NewReportPage(
      {super.key,
      required this.linkedDump,
      this.onSubmit,
      this.existingReport});
  @override
  _NewReportPageState createState() => _NewReportPageState();
}

class _NewReportPageState extends State<NewReportPage> {
  final _dumpService = get<DumpService>();
  final _reportService = get<ReportService>();
  final _authService = get<FirebaseAuthService>();
  final _firebaseStorage = get<FirebaseStorageService>();
  late Report newReport;
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    newReport = _createTempNewReport();
  }

  @override
  Widget build(BuildContext context) {
    return FullscreenPageTemplate(
      appBarLeading: CloseIcon(),
      bottomActionMenu: _buildBottomActionMenu(),
      body: _buildPage(),
    );
  }

  Widget _buildBottomActionMenu() {
    return BottomActionPanel(
      backgroundColor: Theme.of(context).appColors.chipGreen,
      children: [_buildSubmitButton()],
    );
  }

  Widget _buildPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ..._buildNewDumpHeader(),
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDescInput(),
              _buildReportGallery(),
            ],
          ),
        )
      ],
    );
  }

  Report _createTempNewReport() {
    if (widget.existingReport != null) {
      return widget.existingReport!;
    }

    Report newReport = Report(
      name: '',
      description: '',
      id: Uuid().v4(),
      createdByUser: _authService.getCurrentUserUuid(),
      createdDate: DateTime.now(),
      dumpId: widget.linkedDump.id,
      status: ReportStatus.waiting,
    );

    return newReport;
  }

  List<Widget> _buildNewDumpHeader() {
    return [
      Text(widget.existingReport == null ? 'New cleanup report' : 'Edit report',
          style: headingOneBold.copyWith(
              color: Theme.of(context).appColors.nearBlack)),
      AuthorInfoRow(
        authorId: _authService.getCurrentUserUuid(),
        authorInfoPrefix: 'by: ',
        optionalDateInfo:
            '${DateTime.now().day}.${DateTime.now().month}. ${DateTime.now().year}',
      ),
      ReportChipRow(report: newReport),
      LocationListTiles(
        readableAddress: widget.linkedDump.name,
      ),
    ];
  }

  Widget _buildSubmitButton() {
    if (widget.existingReport == null) {
      return Center(child: _buildCreateUpdateButton());
    } else {
      return Expanded(
          child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [_buildCreateUpdateButton(), _buildDeleteButton()],
      ));
    }
  }

  Widget _buildCreateUpdateButton() {
    return ElevatedButton.icon(
        style: ElevatedButton.styleFrom(padding: EdgeInsets.all(10)),
        onPressed: () {
          if (_formKey.currentState!.validate()) {
            if (widget.onSubmit != null) {
              widget.onSubmit!(newReport);
            }

            if (widget.existingReport == null) {
              showSnackBar(context, "Report created successfully!");
              _reportService.createReportDocument(newReport);
              Dump updatedDump = widget.linkedDump.copyWith(
                  linkedCleanupReports: {
                    ...widget.linkedDump.linkedCleanupReports,
                    newReport.id
                  });
              _dumpService.updateDumpDocument(updatedDump);
              _firebaseStorage.massUploadImages(newReport, EntityTypes.report);
            } else {
              showSnackBar(context, "Report updated successfully!");
              _reportService.updateReportDocument(newReport);
            }
            Navigator.pop(context);
          } else {
            showSnackBar(context, "Fill all fields.",
                type: SnackbarTypes.error);
          }
        },
        icon: Icon(
          Icons.done,
          color: Theme.of(context).appColors.greenishWhite,
          size: 20,
        ),
        label: Text(
            widget.existingReport == null
                ? 'Submit cleanup report'
                : 'Update report',
            style: headingFive.copyWith(
                color: Theme.of(context).appColors.greenishWhite)));
  }

  Widget _buildDeleteButton() {
    return ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
            padding: EdgeInsets.all(10),
            backgroundColor: Theme.of(context).appColors.deleteRed),
        onPressed: () {
          _showDeleteDialog();
        },
        icon: Icon(
          Icons.delete,
          color: Theme.of(context).appColors.greenishWhite,
          size: 20,
        ),
        label: Text('Delete cleanup report',
            style: headingFive.copyWith(
                color: Theme.of(context).appColors.greenishWhite)));
  }

  void _showDeleteDialog() {
    return showConfirmationDialog(
      context,
      'Delete cleanup report',
      'Are you sure you want to delete this cleanup report?',
      'Delete',
      () {
        showSnackBar(context, "Report deleted successfully!");
        _reportService.deleteReportDocument(newReport.id);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          safePopUntil(context, RouteNames.dumpPage.toString());
        });
      },
    );
  }

  Widget _buildDescInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 16.0),
        Text('Cleanup description',
            style: headingThree.copyWith(
                color: Theme.of(context).appColors.nearBlack)),
        Padding(padding: EdgeInsets.only(bottom: 5)),
        InputField(
            textEditingController: _descriptionController,
            initialText: newReport.description,
            hint:
                'Write about what you cleaned, how the dump looks like and about everything else that could be useful for others ...',
            label: '',
            onChanged: (value) {
              newReport = newReport.copyWith(description: value);
            },
            maxLines: 3,
            validatorMessage: 'Please enter description of this cleanup'),
      ],
    );
  }

  Widget _buildReportGallery() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 16.0),
        // Allow image upload only if not editing existing report
        if (widget.existingReport == null) ...[
          ImageUploadPreview(
              newEntity: newReport,
              imageIdsFuture: _firebaseStorage.fetchEntityImages(
                  entity: newReport, entityType: EntityTypes.dump),
              onLocalImageAdded: (Report reportWithNewImage) {
                setState(() {
                  newReport =
                      newReport.copyWith(imageIds: reportWithNewImage.imageIds);
                });
              })
        ],
      ],
    );
  }
}
