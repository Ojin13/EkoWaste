import 'package:ecowaste/enums/route_names.dart';
import 'package:ecowaste/model/database_entity.dart';
import 'package:ecowaste/pages/dumps/dump_page.dart';
import 'package:ecowaste/pages/reports/report_page.dart';
import 'package:ecowaste/theme/light_theme.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:ecowaste/widget/dumps/dump_chip_row.dart';
import 'package:ecowaste/widget/common/entity_preview_image.dart';
import 'package:ecowaste/functions/pushNamedMaterialRoute.dart';
import 'package:ecowaste/widget/report/report_chip_row.dart';
import 'package:ecowaste/widget/common/rounded_container.dart';
import 'package:ecowaste/widget/common/skeletonizer_template.dart';
import 'package:ecowaste/widget/buttons/transparent_button.dart';
import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../enums/entity_types.dart';
import '../../model/dump.dart';
import '../../model/report.dart';

class EntityCard extends StatelessWidget {
  final EntityTypes entityType;
  final Stream<DatabaseEntity?> currentEntityStream;
  final Function? onCardTap;
  final bool allowTap;
  final bool showArrow;
  final DatabaseEntity? dummyEntity;
  final bool showChipRow;
  final List<Widget>? customContent;
  final Color? backgroundColor;
  final bool smallImage;
  final bool isButton;

  const EntityCard({
    super.key,
    required this.currentEntityStream,
    required this.entityType,
    this.onCardTap,
    this.customContent,
    this.dummyEntity,
    this.backgroundColor,
    this.showArrow = true,
    this.allowTap = true,
    this.showChipRow = true,
    this.smallImage = false,
    this.isButton = true,
  });

  @override
  Widget build(BuildContext context) {
    // Dummy dump can be used to display prompt se select a dump etc..
    if (dummyEntity != null) {
      return _buildCardBody(context, dummyEntity!);
    }

    return StreamBuilder(
        stream: currentEntityStream,
        builder: (context, snapshot) {
          return _buidCardLoader(context, snapshot);
        });
  }

  Widget _buidCardLoader(
      BuildContext context, AsyncSnapshot<DatabaseEntity?> snapshot) {
    bool isLoading = !snapshot.hasData;
    DatabaseEntity entity = isLoading ? _getDummyEntity() : snapshot.data!;

    return SkeletonizerTemplate(
        isLoading: isLoading, child: _buildCardBody(context, entity));
  }

  Widget _buildCardBody(BuildContext context, DatabaseEntity entity) {
    return RoundedContainer(
        backgroundColor: backgroundColor,
        child: isButton
            ? TransparentButton(
                onPressed: () {
                  if (!allowTap) {
                    return;
                  }

                  if (onCardTap != null) {
                    onCardTap!(entity);
                    return;
                  }

                  pushRoute(
                    context,
                    name: entityType == EntityTypes.dump
                        ? RouteNames.dumpPage.toString()
                        : RouteNames.reportPage.toString(),
                    root: true,
                    page: entityType == EntityTypes.dump
                        ? DumpPage(dump: entity as Dump)
                        : ReportPage(report: entity as Report),
                  )();
                },
                child: _buildCardContent(entity, context))
            : _buildCardContent(entity, context));
  }

  Widget _buildCardContent(DatabaseEntity entity, BuildContext context) {
    return Container(
        padding: smallImage ? EdgeInsets.all(8) : EdgeInsets.all(0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _buildEntityImage(entity, context),
            Expanded(
                child: Container(
                    padding:
                        EdgeInsets.only(top: showChipRow ? 2 : 0, right: 10),
                    child: SizedBox(
                      height: _bodyHeight,
                      child: Column(
                        mainAxisAlignment: showChipRow
                            ? MainAxisAlignment.start
                            : MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: customContent ??
                            [
                              Text(entity.name,
                                  style: headingFour.copyWith(
                                      color: Theme.of(context)
                                          .appColors
                                          .nearBlack),
                                  overflow: TextOverflow.ellipsis,
                                  softWrap: false),
                              Text(entity.description,
                                  style: headingFive.copyWith(
                                      color:
                                          Theme.of(context).appColors.darkGrey),
                                  overflow: TextOverflow.ellipsis,
                                  softWrap: false),
                              if (showChipRow) ...[
                                SizedBox(height: 5),
                                _getChipRow(entity)
                              ]
                            ],
                      ),
                    ))),
            if (showArrow) ...[
              SizedBox(
                height: _bodyHeight,
                child: Center(
                  child: Icon(
                    Icons.arrow_forward_ios,
                    color:
                        Theme.of(context).appColors.baseGreen.withOpacity(0.75),
                    size: 20,
                  ),
                ),
              )
            ]
          ],
        ));
  }

  DatabaseEntity _getDummyEntity() {
    return entityType == EntityTypes.dump ? Dump.empty() : Report.empty();
  }

  Widget _getChipRow(DatabaseEntity entity) {
    if (entityType == EntityTypes.dump) {
      return DumpChipRow(
          dump: entity as Dump, onlyCoreChips: true, smallSize: true);
    } else {
      return ReportChipRow(report: entity as Report, smallSize: true);
    }
  }

  Widget _buildEntityImage(DatabaseEntity entity, BuildContext context) {
    double imageBorderRadius = smallImage ? 6 : 12;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(imageBorderRadius),
        border: Border.all(
          color: Theme.of(context).appColors.baseBlack,
          width: 1,
        ),
      ),
      margin: EdgeInsets.only(right: 10),
      child: RoundedContainer(
        containerRadius: imageBorderRadius - 1,
        child: EntityPreviewImage(
          entity: entity,
          entityType: entityType,
          width: _bodyHeight,
          height: _bodyHeight,
        ),
      ),
    );
  }

  double get _bodyHeight => smallImage ? 50 : 75;
}
