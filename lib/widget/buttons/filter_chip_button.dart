import 'package:ecowaste/theme/theme_extension.dart';
import 'package:flutter/material.dart';

import '../../app/ioc/ioc_container.dart';
import '../../service/dump_service.dart';
import '../../theme/light_theme.dart';
import '../icon_chip.dart';

class FilterChipButton extends StatefulWidget {
  final String chipText;
  final Function(bool) onFilterChipPressed;
  final bool isFilterVisible;
  const FilterChipButton(
      {super.key,
      required this.onFilterChipPressed,
      this.isFilterVisible = false,
      this.chipText = 'Filters'});

  @override
  _FilterChipButtonState createState() => _FilterChipButtonState();
}

class _FilterChipButtonState extends State<FilterChipButton> {
  final _dumpService = get<DumpService>();
  bool _chipActivated = false;

  @override
  void didUpdateWidget(covariant FilterChipButton oldWidget) {
    super.didUpdateWidget(oldWidget);

    // State of this chip can be also changed from outside - for example when user
    // closes the filter panel by clicking on the map. Then we need to update the state
    // of this chip as well.
    if (widget.isFilterVisible != oldWidget.isFilterVisible) {
      setState(() {
        _chipActivated = widget.isFilterVisible;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return IconChip(
      customColor: _getFilterChipColor(),
      customContentColor: _getFilterChipColor(reverse: true),
      chipText: _getFilterChipText(),
      chipIcon: Icon(Icons.filter_alt),
      onPressed: () {
        setState(() {
          _chipActivated = !_chipActivated;
          widget.onFilterChipPressed(_chipActivated);
        });
      },
    );
  }

  String _getFilterChipText() {
    if (_dumpService.getNumberOfActiveFilters() == 0) {
      return widget.chipText;
    } else {
      return '${widget.chipText} (${_dumpService.getNumberOfActiveFilters()})';
    }
  }

  Color _getFilterChipColor({bool reverse = false}) {
    if (_dumpService.getNumberOfActiveFilters() == 0 && !_chipActivated) {
      return reverse
          ? Theme.of(context).appColors.baseGreen
          : Theme.of(context).appColors.chipGreen;
    } else {
      return reverse
          ? Theme.of(context).appColors.chipGreen
          : Theme.of(context).appColors.baseGreen;
    }
  }
}
