import 'package:ecowaste/app/widget/app_root.dart';
import 'package:ecowaste/enums/snackbar_types.dart';
import 'package:ecowaste/theme/dark_theme.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:flutter/material.dart';

void showSnackBar(BuildContext context, String message,
    {SnackbarTypes type = SnackbarTypes.success, bool showIcon = true}) {
  try {
    final _context = AppRoot.navKey.currentContext;

    if (_context == null) {
      return;
    }

    if (ScaffoldMessenger.of(_context).mounted) {
      ScaffoldMessenger.of(_context).removeCurrentSnackBar();
    }

    ScaffoldMessenger.of(_context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(8),
        content: Row(
          children: [
            if (showIcon) ...[
              Icon(type == SnackbarTypes.success ? Icons.check : Icons.error,
                  color: Theme.of(_context).appColors.greenishWhite),
              SizedBox(width: 5),
            ],
            Expanded(
              child: Text(
                message,
                style: headingFour.copyWith(
                    color: Theme.of(_context).appColors.greenishWhite),
                overflow: TextOverflow.ellipsis,
              ),
            )
          ],
        ),
        backgroundColor: type == SnackbarTypes.success
            ? Theme.of(_context).appColors.baseGreen
            : Theme.of(_context).appColors.deleteRed,
      ),
    );
  } catch (e) {
    print(e);
  }
}
