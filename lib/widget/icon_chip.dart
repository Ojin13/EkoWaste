import 'package:ecowaste/theme/light_theme.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:flutter/material.dart';

class IconChip extends StatelessWidget {
  final String chipText;
  final Icon? chipIcon;
  final bool smallSize;
  final Function? onPressed;
  final Color? customColor;
  final Color? customContentColor;

  const IconChip({
    super.key,
    required this.chipText,
    this.chipIcon,
    this.onPressed,
    this.smallSize = false,
    this.customColor,
    this.customContentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
        margin: EdgeInsets.only(right: 8.0),
        child: onPressed == null
            ? _getDumpChip(context)
            : ActionChip(
                backgroundColor:
                    customColor ?? Theme.of(context).appColors.chipGreen,
                iconTheme: IconThemeData(
                    color: customContentColor ??
                        Theme.of(context).appColors.baseGreen),
                label: Text(chipText,
                    style: headingSix.copyWith(
                        color: customContentColor ??
                            Theme.of(context).appColors.baseGreen)),
                avatar: chipIcon,
                onPressed: () {
                  onPressed!();
                },
              ));
  }

  Widget _getDumpChip(BuildContext context) {
    if (smallSize) {
      return ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Container(
              color: customColor ?? Theme.of(context).appColors.chipGreen,
              padding: chipIcon == null
                  ? EdgeInsets.symmetric(horizontal: 10, vertical: 2)
                  : EdgeInsets.only(left: 10, right: 14, top: 2, bottom: 2),
              child: Row(
                children: [
                  if (chipIcon != null) ...[
                    Container(
                        padding: EdgeInsets.only(right: 5),
                        child: Icon(chipIcon!.icon,
                            size: 15,
                            color: customContentColor ??
                                Theme.of(context).appColors.baseGreen))
                  ],
                  Text(chipText,
                      style: headingSix.copyWith(
                          color: customContentColor ??
                              Theme.of(context).appColors.baseGreen))
                ],
              )));
    } else {
      return Chip(
        backgroundColor: customColor ?? Theme.of(context).appColors.chipGreen,
        label: Text(chipText,
            style: headingSix.copyWith(
                color: customContentColor ??
                    Theme.of(context).appColors.baseGreen)),
        avatar: chipIcon,
      );
    }
  }
}
