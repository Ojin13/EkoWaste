import 'package:ecowaste/theme/theme_extension.dart';
import 'package:ecowaste/widget/common/entity_card.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:uuid/uuid.dart';

import '../app/ioc/ioc_container.dart';
import '../enums/entity_types.dart';
import '../model/dump.dart';
import '../service/dump_service.dart';
import '../theme/light_theme.dart';
import 'dumps/dump_search_card.dart';

class LinkedDumpPanel extends StatelessWidget {
  final String? currentDumpId;
  final String heading;
  final _dumpService = get<DumpService>();
  final Function? linkFunction;
  final Function? clearFunction;
  final bool allowDumpSelection;
  final bool showOptionalIndicator;
  final bool showArrow;
  final bool allowTap;

  LinkedDumpPanel({
    super.key,
    this.linkFunction,
    this.clearFunction,
    required this.currentDumpId,
    this.heading = 'Linked dump:',
    this.allowDumpSelection = true,
    this.showOptionalIndicator = false,
    this.showArrow = true,
    this.allowTap = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.only(top: 10, bottom: 5),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(heading,
                  style: headingThree.copyWith(
                      color: Theme.of(context).appColors.nearBlack)),
              if (isDumpLinked && allowDumpSelection)
                _buildClearSelectedDumpButton(),
              if (!isDumpLinked && showOptionalIndicator)
                Text("(Optional)",
                    style: headingFour.copyWith(
                        color: Theme.of(context).appColors.darkGrey))
            ],
          ),
        ),
        EntityCard(
          entityType: EntityTypes.dump,
          isButton: allowTap,
          currentEntityStream: _getDumpStreamById(currentDumpId),
          dummyEntity: !isDumpLinked ? _getDummyDump() : null,
          showChipRow: !isDumpLinked ? false : true,
          showArrow: showArrow
              ? allowDumpSelection
                  ? false
                  : true
              : false,
          onCardTap: allowDumpSelection
              ? (Dump dump) {
                  if (linkFunction != null) {
                    linkFunction!();
                  }
                }
              : null,
        )
      ],
    );
  }

  Stream<Dump?> _getDumpStreamById(String? dumpId) {
    if (dumpId == null || dumpId.isEmpty) {
      return Stream.empty();
    }

    return _dumpService.getDumpStreamById(dumpId);
  }

  Dump _getDummyDump() {
    return Dump(
        id: Uuid().v4(),
        name: "No dump selected",
        createdByUser: "",
        createdDate: DateTime.now(),
        description: "Click to chose a dump for this event",
        position: LatLng(0, 0));
  }

  Widget _buildClearSelectedDumpButton() {
    return TextButton(
      onPressed: () {
        if (clearFunction != null) {
          clearFunction!();
        }
      },
      child: Row(
        children: [
          Text(
            "Clear selection",
            style: headingFour,
          ),
          SizedBox(width: 5),
          Icon(
            Icons.close,
            size: 25,
          )
        ],
      ),
    );
  }

  bool get isDumpLinked => currentDumpId != null && currentDumpId!.isNotEmpty;
}
