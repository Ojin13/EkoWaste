import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:ecowaste/enums/sort_by_values.dart';
import 'package:ecowaste/theme/app_colors.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:flutter/material.dart';
import '../theme/light_theme.dart';

class SortByDropdown extends StatefulWidget {
  final Function onSortByChange;
  final List<SortByValues> dropdownValues;
  final String lable;
  final SortByValues initialValue;

  const SortByDropdown(
      {super.key,
      required this.onSortByChange,
      required this.dropdownValues,
      required this.lable,
      required this.initialValue});

  @override
  _SortByDropdownState createState() => _SortByDropdownState();
}

class _SortByDropdownState extends State<SortByDropdown> {
  SortByValues? _dropdownValue;
  bool _isDropdownOpen = false;

  @override
  void initState() {
    super.initState();
    _dropdownValue = widget.initialValue;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(widget.lable,
            style: headingFour.copyWith(
                color: Theme.of(context).appColors.nearBlack)),
        SizedBox(width: 10),
        DropdownButton2<SortByValues>(
            onMenuStateChange: (isMenuOpen) {
              setState(() {
                _isDropdownOpen = isMenuOpen;
              });
            },
            value: _dropdownValue,
            style: headingFour.copyWith(
                color: Theme.of(context).appColors.nearBlack),
            onChanged: (SortByValues? newValue) {
              setState(() {
                _dropdownValue = newValue!;
                widget.onSortByChange(newValue);
              });
            },
            dropdownStyleData: DropdownStyleData(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 6.0,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
            ),
            items: widget.dropdownValues
                .map<DropdownMenuItem<SortByValues>>((SortByValues value) {
              return DropdownMenuItem<SortByValues>(
                value: value,
                child: Text(_getSortByLabel(value),
                    style: headingFive.copyWith(color: nearBlack),
                    overflow: TextOverflow.visible,
                    softWrap: false),
              );
            }).toList(),
            customButton: Container(
              padding: EdgeInsets.symmetric(horizontal: 5, vertical: 5),
              child: Row(
                children: [
                  Text(_getSortByLabel(_dropdownValue),
                      style: headingFive.copyWith(
                          color: Theme.of(context).appColors.darkGrey)),
                  Padding(padding: EdgeInsets.only(left: 5)),
                  Icon(
                    _isDropdownOpen
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: Theme.of(context).appColors.darkGreen,
                  ),
                ],
              ),
            )),
      ],
    );
  }

  String _getSortByLabel(SortByValues? value) {
    switch (value) {
      case SortByValues.distance:
        return 'Distance';
      case SortByValues.size:
        return 'Area size';
      case SortByValues.difficulty:
        return 'Difficulty';
      case SortByValues.ascending:
        return 'Ascending';
      case SortByValues.descending:
        return 'Descending';
      default:
        return 'Distance';
    }
  }
}
