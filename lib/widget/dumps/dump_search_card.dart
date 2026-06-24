import 'package:ecowaste/enums/route_names.dart';
import 'package:ecowaste/pages/dumps/dump_page.dart';
import 'package:ecowaste/theme/light_theme.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:ecowaste/utils/string_trimmer.dart';
import 'package:ecowaste/widget/dumps/dump_chip_row.dart';
import 'package:ecowaste/widget/common/entity_preview_image.dart';
import 'package:ecowaste/functions/pushNamedMaterialRoute.dart';
import 'package:ecowaste/widget/common/rounded_container.dart';
import 'package:ecowaste/widget/common/skeletonizer_template.dart';
import 'package:ecowaste/widget/buttons/transparent_button.dart';
import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../enums/entity_types.dart';
import '../../model/dump.dart';

class DumpSearchCard extends StatelessWidget {
  final Stream<Dump?> currentDumpStream;
  final Function? onCardTap;
  final bool allowTap;
  final bool showArrow;
  final Dump? dummyDump;
  final bool showChipRow;

  DumpSearchCard(
      {super.key,
      required this.currentDumpStream,
      this.onCardTap,
      this.showArrow = true,
      this.dummyDump,
      this.allowTap = true,
      this.showChipRow = true});

  @override
  Widget build(BuildContext context) {
    // Dummy dump can be used to display prompt se select a dump etc..
    if (dummyDump != null) {
      return _buildCardBody(context, dummyDump!);
    }

    return StreamBuilder(
        stream: currentDumpStream,
        builder: (context, snapshot) {
          return _buidCardLoader(context, snapshot);
        });
  }

  Widget _buidCardLoader(BuildContext context, AsyncSnapshot<Dump?> snapshot) {
    bool isLoading = !snapshot.hasData;
    Dump dump = isLoading ? Dump.empty() : snapshot.data!;

    return SkeletonizerTemplate(
        isLoading: isLoading, child: _buildCardBody(context, dump));
  }

  Widget _buildCardBody(BuildContext context, Dump dump) {
    double imageBorderRadius = 12;

    return TransparentButton(
      onPressed: () {
        if (!allowTap) {
          return;
        }

        if (onCardTap != null) {
          onCardTap!(dump);
          return;
        }
        pushRoute(context,
            name: RouteNames.dumpPage.toString(),
            root: true,
            page: DumpPage(dump: dump));
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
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
                entity: dump,
                entityType: EntityTypes.dump,
                width: 75,
                height: 75,
              ),
            ),
          ),
          Expanded(
              child: Container(
                  padding: EdgeInsets.only(top: showChipRow ? 2 : 0, right: 10),
                  child: SizedBox(
                    height: 75,
                    child: Column(
                      mainAxisAlignment: showChipRow
                          ? MainAxisAlignment.start
                          : MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(dump.name,
                            style: headingFour.copyWith(
                                color: Theme.of(context).appColors.nearBlack),
                            overflow: TextOverflow.ellipsis,
                            softWrap: false),
                        Text(dump.description,
                            style: headingFive.copyWith(
                                color: Theme.of(context).appColors.darkGrey),
                            overflow: TextOverflow.ellipsis,
                            softWrap: false),
                        if (showChipRow) ...[
                          SizedBox(height: 5),
                          DumpChipRow(
                            dump: dump,
                            onlyCoreChips: true,
                            smallSize: true,
                          ),
                        ]
                      ],
                    ),
                  ))),
          if (showArrow) ...[
            SizedBox(
              height: 75,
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
      ),
    );
  }
}
