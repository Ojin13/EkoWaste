import 'package:ecowaste/enums/entity_types.dart';
import 'package:ecowaste/functions/pushNamedMaterialRoute.dart';
import 'package:ecowaste/theme/light_theme.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:ecowaste/utils/date_time_formatter.dart';
import 'package:ecowaste/utils/dump_properties_config.dart';
import 'package:ecowaste/widget/common/author_info_row.dart';
import 'package:ecowaste/widget/card_header.dart';
import 'package:ecowaste/widget/dumps/dump_chip_row.dart';
import 'package:ecowaste/widget/common/fullscreen_container.dart';
import 'package:ecowaste/widget/images/image_gallery_wrapper.dart';
import 'package:ecowaste/widget/location_list_tiles.dart';
import 'package:ecowaste/widget/report/report_tab_bar.dart';
import 'package:flutter/material.dart';
import '../../app/ioc/ioc_container.dart';
import '../../enums/route_names.dart';
import '../../model/dump.dart';
import '../../model/report.dart';
import '../../pages/dumps/dump_page.dart';
import '../../service/dump_service.dart';
import '../../service/firebase/firebase_storage_service.dart';
import '../../service/report_service.dart';

class DumpCard extends StatelessWidget {
  final Dump dump;
  final bool showHeader;
  final bool showAllInfo;
  final bool extraPadding;
  final _dumpService = get<DumpService>();
  final _reportService = get<ReportService>();
  DumpCard({
    super.key,
    required this.dump,
    this.showHeader = true,
    this.extraPadding = false,
    this.showAllInfo = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: _getPadding(),
      width: double.infinity,
      clipBehavior: Clip.none,
      child: SingleChildScrollView(
        clipBehavior: Clip.none,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showHeader) CardHeader(),

            // Name of the dump
            Text(dump.name,
                style: headingOneBold.copyWith(
                    color: Theme.of(context).appColors.nearBlack)),

            if (showAllInfo) ...[
              AuthorInfoRow(
                authorId: dump.createdByUser,
                authorInfoPrefix: 'Registed by: ',
                optionalDateInfo: DateTimeFormatter.format(dump.createdDate),
              ),
            ],

            DumpChipRow(dump: dump),

            if (showAllInfo) ...[
              LocationListTiles(
                position: dump.position,
                readableAddress: dump.readableAddress,
              ),
            ],

            _buildDumpDescription(context),

            if (showAllInfo && dump.materialIds.isNotEmpty) ...[
              SizedBox(height: 10),
              _buildDumpMaterials(context),
            ],

            _buildDumpImages(),

            if (!showAllInfo) ...[
              Padding(
                padding: EdgeInsets.only(top: 20),
                child: ElevatedButton.icon(
                  onPressed: () {
                    // For some reason does not work.. Use Navigator directly instead
                    // pushRoute(context, name: RouteNames.dumpPage.toString(), root: false, page: DumpPage(dump: dump));

                    Navigator.of(context).push(
                      MaterialPageRoute(
                        settings: RouteSettings(),
                        builder: (context) {
                          return DumpPage(dump: dump);
                        },
                      ),
                    );
                  },
                  icon: Icon(
                    Icons.arrow_forward_ios_sharp,
                    color: Theme.of(context).appColors.greenishWhite,
                  ),
                  label: Text("Open ${dump.isBin ? "bin" : "dump"}",
                      style: headingFour.copyWith(
                          color: Theme.of(context).appColors.greenishWhite)),
                  style: ElevatedButton.styleFrom(
                      minimumSize: Size(double.infinity, 45)),
                ),
              ),
            ],

            if (!dump.isBin && showAllInfo) ...[
              ReportTabBar(
                reportedDump: dump,
              ),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildDumpDescription(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Description:',
              style: headingThree.copyWith(
                  color: Theme.of(context).appColors.nearBlack)),
          Text(dump.description,
              style: headingFour.copyWith(
                  color: Theme.of(context).appColors.darkGrey)),
        ],
      ),
    );
  }

  EdgeInsetsGeometry _getPadding() {
    // This adds extra bottom padding to avoid actionPanel from overlapping the content of this widget.
    // (Action panel is absolutely positioned at the bottom of the screen)
    if (extraPadding) {
      return EdgeInsets.only(
          bottom: actionPanelHeight,
          left: contentPadding,
          right: contentPadding);
    }
    return EdgeInsets.all(contentPadding);
  }

  Widget _buildDumpImages() {
    // Fetch all the reports of the dump and get all the image ids from them.
    // This way we can show all the images of the dump and its reports in the gallery.
    return StreamBuilder(
        stream: _reportService.getDumpReports(dump),
        builder: (context, snapshot) {
          List<Report> dumpReports = snapshot.data ?? [];
          Set<String> allImageIds = {};

          for (var report in dumpReports) {
            allImageIds.addAll(report.imageIds);
          }

          return ImageGalleryWrapper(
            entity: dump,
            customPlaceholderImageIds: allImageIds.union(dump.imageIds),
            imageIdsFuture:
                _dumpService.fetchDumpAndItsReportsImages(dump: dump),
          );
        });
  }

  Widget _buildDumpMaterials(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Materials:',
              style: headingThree.copyWith(
                  color: Theme.of(context).appColors.nearBlack)),
          SizedBox(height: 5),
          Wrap(
              children: dump.materialIds.map(
            (materialId) {
              return Container(
                margin: EdgeInsets.only(right: 5, bottom: 5),
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Theme.of(context).appColors.chipGreen,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  DumpPropertiesConfig.getDumpMaterialById(materialId).name,
                  style: headingFive.copyWith(
                      color: Theme.of(context).appColors.baseGreen),
                ),
              );
            },
          ).toList())
        ],
      ),
    );
  }
}
