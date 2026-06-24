import 'package:ecowaste/theme/theme_extension.dart';
import 'package:flutter/material.dart';

import '../../theme/dark_theme.dart';

class LabeledRadio extends StatelessWidget {
  final String label;
  final Function onChanged;
  final dynamic value;
  final dynamic currentValue;
  const LabeledRadio({
    super.key,
    required this.label,
    required this.onChanged,
    required this.value,
    required this.currentValue,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        onChanged(value);
      },
      child: Row(
        children: [
          Text(label,
              style: headingFive.copyWith(
                  color: Theme.of(context).appColors.nearBlack)),
          Radio(
            value: value,
            groupValue: currentValue,
            visualDensity: VisualDensity.compact,
            onChanged: (value) {
              onChanged(value);
            },
          ),
        ],
      ),
    );
  }
}
