import 'package:ecowaste/theme/theme_extension.dart';
import 'package:flutter/material.dart';

import '../../theme/dark_theme.dart';

class ErrorMessage extends StatelessWidget {
  final String errorMessage;
  final bool showIcon;
  const ErrorMessage(
      {super.key, required this.errorMessage, this.showIcon = true});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (showIcon) ...[
          Icon(Icons.error, color: Theme.of(context).appColors.deleteRed),
          SizedBox(width: 5),
        ],
        Expanded(
          child: Text(
            errorMessage,
            style: headingFour.copyWith(
                color: Theme.of(context).appColors.deleteRed),
          ),
        )
      ],
    );
  }
}
