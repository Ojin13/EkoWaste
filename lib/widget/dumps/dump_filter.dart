import 'package:ecowaste/enums/entity_types.dart';
import 'package:ecowaste/theme/light_theme.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:flutter/material.dart';

import '../../app/ioc/ioc_container.dart';
import '../../service/dump_service.dart';
import '../../utils/dump_properties_config.dart';

class DumpFilter extends StatefulWidget {
  const DumpFilter({Key? key}) : super(key: key);

  @override
  _DumpFilterState createState() => _DumpFilterState();
}

class _DumpFilterState extends State<DumpFilter> {
  final _dumpService = get<DumpService>();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: 10, bottom: 20),
      width: double.infinity,
      decoration: BoxDecoration(
        boxShadow: [mildBoxShadow],
      ),
      child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: EdgeInsets.all(15),
            color: Theme.of(context).appColors.greenishWhite,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildFilterHeader(),
                SizedBox(height: 15),
                ..._buildDumpSizeFilter(),
                SizedBox(height: 15),
                ..._buildTerrainDifficultyFilter(),
                SizedBox(height: 15),
                ..._buildRecyclingBinsFilter(),
                SizedBox(height: 15),
                ..._buildDumpDistanceFilter(),
                SizedBox(height: 10),
              ],
            ),
          )),
    );
  }

  List<Widget> _buildRecyclingBinsFilter() {
    return [
      Text("Recycling bin type",
          style: headingThree.copyWith(
              color: Theme.of(context).appColors.nearBlack)),
      SizedBox(height: 6),
      Row(
        children: [
          _buildCheckbox(
            "Glass",
            _dumpService.binTypeFilterSubject.value
                .contains(EntityTypes.glassBin),
            (value) {
              setStateIfMounted(() {
                _dumpService.toggleBinTypeFilter(EntityTypes.glassBin);
              });
            },
          ),
          _buildCheckbox(
            "Plastic",
            _dumpService.binTypeFilterSubject.value
                .contains(EntityTypes.plasticBin),
            (value) {
              setStateIfMounted(() {
                _dumpService.toggleBinTypeFilter(EntityTypes.plasticBin);
              });
            },
          ),
          _buildCheckbox(
            "Paper",
            _dumpService.binTypeFilterSubject.value
                .contains(EntityTypes.paperBin),
            (value) {
              setStateIfMounted(() {
                _dumpService.toggleBinTypeFilter(EntityTypes.paperBin);
              });
            },
          ),
        ],
      ),
    ];
  }

  List<Widget> _buildDumpSizeFilter() {
    return _buildDumpPropertyFilter(
      "Dump size",
      DumpPropertiesConfig.dumpSizeProperties,
      _dumpService.dumpSizeFilterSubject.value,
      (int size) {
        _dumpService.toggleDumpSizeFilter(size);
      },
    );
  }

  List<Widget> _buildTerrainDifficultyFilter() {
    return _buildDumpPropertyFilter(
      "Terrain difficulty",
      DumpPropertiesConfig.terrainDifficultyProperties,
      _dumpService.terrainDifficultyFilterSubject.value,
      (int difficulty) {
        _dumpService.toggleTerrainDifficultyFilter(difficulty);
      },
    );
  }

  List<Widget> _buildDumpDistanceFilter() {
    const double maxDistance = 100;

    return [
      Row(
        children: [
          Text('Max distance:',
              style: headingThree.copyWith(
                  color: Theme.of(context).appColors.nearBlack)),
          SizedBox(width: 15),
          Text(
            _getDistanceLabel(
                _dumpService.dumpDistanceFilterSubject.value.ceil()),
            style: headingFive.copyWith(
                color: Theme.of(context).appColors.darkGreen),
          ),
        ],
      ),
      SizedBox(height: 6),
      Slider(
        value: _dumpService.dumpDistanceFilterSubject.value,
        min: 0,
        max: maxDistance,
        divisions: maxDistance.toInt(),
        inactiveColor: Theme.of(context).appColors.darkGrey.withOpacity(0.5),
        label: _getDistanceLabel(
            _dumpService.dumpDistanceFilterSubject.value.ceil()),
        onChanged: (value) {
          setStateIfMounted(() {
            _dumpService.dumpDistanceFilterSubject.value = value;
          });
        },
      ),
    ];
  }

  String _getDistanceLabel(int distance) {
    if (distance == 0) {
      return 'Unlimited';
    } else if (distance < 1) {
      return 'Nearby';
    } else {
      return '${distance.ceil()} km';
    }
  }

  List<Widget> _buildDumpPropertyFilter(
      String label,
      List<DumpProperty> selectedProperties,
      List<int> currentFilter,
      Function(int) onChanged) {
    return [
      Text(label,
          style: headingThree.copyWith(
              color: Theme.of(context).appColors.nearBlack)),
      SizedBox(height: 6),
      Row(
        children: [
          for (DumpProperty property in selectedProperties)
            _buildCheckbox(
              property.stringValue,
              currentFilter.contains(property.numericValue),
              (value) {
                setStateIfMounted(() {
                  onChanged(property.numericValue);
                });
              },
            ),
        ],
      ),
    ];
  }

  Widget _buildCheckbox(String label, bool value, Function(bool?) onChanged) {
    return Row(
      children: [
        SizedBox(
          width: 20,
          height: 20,
          child: Checkbox(
            value: value,
            onChanged: onChanged,
            splashRadius: 0,
          ),
        ),
        Padding(padding: EdgeInsets.only(right: 5)),
        GestureDetector(
          onTap: () {
            onChanged(!value);
          },
          child: Text(label,
              style: headingFive.copyWith(
                  color: Theme.of(context).appColors.nearBlack)),
        ),
        Padding(padding: EdgeInsets.only(right: 15)),
      ],
    );
  }

  Widget _buildFilterHeader() {
    return Row(
      children: [
        Text('Filter',
            style: headingOne.copyWith(
                color: Theme.of(context).appColors.nearBlack)),
        Spacer(),
        ElevatedButton.icon(
            style: ButtonStyle(
                visualDensity: VisualDensity.compact,
                backgroundColor: WidgetStateProperty.all<Color>(
                    Theme.of(context).appColors.deleteRed)),
            onPressed: () {
              setStateIfMounted(() {
                _dumpService.resetDumpFilters();
              });
            },
            label: Text(
              'Reset filter',
              style: headingFive,
            ),
            icon: Icon(
              Icons.refresh,
              color: Theme.of(context).appColors.greenishWhite,
            )),
      ],
    );
  }

  void setStateIfMounted(VoidCallback fn) {
    if (mounted) {
      setState(fn);
    }
  }
}
