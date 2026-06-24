import 'package:ecowaste/app/ioc/ioc_container.dart';
import 'package:ecowaste/service/position_tracker.dart';
import 'package:ecowaste/utils/distance_counter.dart';
import 'package:flutter/material.dart';

import '../../enums/entity_types.dart';
import '../../model/dump.dart';
import '../icon_chip.dart';

class DumpChipRow extends StatelessWidget {
  final Dump dump;
  final bool showIcons;
  final bool onlyCoreChips;
  final bool smallSize;
  final _positionTracker = get<PositionTracker>();

  DumpChipRow(
      {super.key,
      required this.dump,
      this.showIcons = true,
      this.onlyCoreChips = false,
      this.smallSize = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: smallSize ? 20 : 45,
      child: ListView(
        clipBehavior: Clip.none,
        scrollDirection: Axis.horizontal,
        children: _generateDumpChips(),
      ),
    );
  }

  List<Widget> _generateDumpChips() {
    List<Widget> chips = [];

    if (!dump.isBin) {
      chips.add(IconChip(
          smallSize: smallSize,
          chipText: _getSizeText(),
          chipIcon: _checkIcon(Icon(Icons.circle_outlined))));
      chips.add(IconChip(
          smallSize: smallSize,
          chipText: _getTerrainDifficultyText(),
          chipIcon: _checkIcon(Icon(Icons.terrain))));
    } else {
      chips.add(IconChip(
          smallSize: smallSize,
          chipText: _getBinText,
          chipIcon: _checkIcon(Icon(Icons.delete))));
    }

    chips.add(IconChip(
        smallSize: smallSize,
        chipText: _getDistanceText,
        chipIcon: _checkIcon(Icon(Icons.location_on_outlined))));

    if (!onlyCoreChips) {
      if (dump.isNew) {
        chips.add(IconChip(
            smallSize: smallSize,
            chipText: 'Newly added',
            chipIcon: Icon(Icons.star_rate_outlined)));
      }
    }

    return chips;
  }

  Icon? _checkIcon(Icon icon) {
    if (showIcons) {
      return icon;
    }
    return null;
  }

  String _getSizeText() {
    if (dump.areaSize == 1) {
      return smallSize ? 'Tiny' : 'Tiny dump (1 - 5m²)';
    } else if (dump.areaSize == 2) {
      return smallSize ? 'Small' : 'Small dump (5 - 10m²)';
    } else if (dump.areaSize == 3) {
      return smallSize ? 'Medium' : 'Medium dump (10 - 20m²)';
    } else if (dump.areaSize == 4) {
      return smallSize ? 'Large' : 'Large dump (20 - 50m²)';
    } else if (dump.areaSize == 5) {
      return smallSize ? 'Huge' : 'Huge size (50 - 100m²)';
    } else {
      return 'Unknown size';
    }
  }

  String _getTerrainDifficultyText() {
    if (dump.terrainDifficulty == 1) {
      return smallSize ? 'Easy' : 'Easy terrain';
    } else if (dump.terrainDifficulty == 2) {
      return smallSize ? 'Normal' : 'Normal terrain';
    } else if (dump.terrainDifficulty == 3) {
      return smallSize ? 'Medium' : 'Medium terrain';
    } else if (dump.terrainDifficulty == 4) {
      return smallSize ? 'Hard' : 'Hard terrain';
    } else if (dump.terrainDifficulty == 5) {
      return smallSize ? 'Extreme' : 'Extreme terrain';
    } else {
      return 'Unknown terrain';
    }
  }

  String get _getDistanceText {
    int distanceInKm = DistanceCounter.getDistance(
        dump.position, _positionTracker.currentUserPosition);

    if (distanceInKm < 1) {
      return '${DistanceCounter.getDistance(
        dump.position,
        _positionTracker.currentUserPosition,
        getInMeters: true,
      )} m';
    }

    return '$distanceInKm km';
  }

  String get _getBinText {
    if (dump.binType == EntityTypes.glassBin) {
      return 'Glass bin';
    } else if (dump.binType == EntityTypes.plasticBin) {
      return 'Plastic bin';
    } else if (dump.binType == EntityTypes.paperBin) {
      return 'Paper bin';
    } else if (dump.binType == EntityTypes.generalBin) {
      return 'General bin';
    } else {
      return 'Unknown bin';
    }
  }
}
