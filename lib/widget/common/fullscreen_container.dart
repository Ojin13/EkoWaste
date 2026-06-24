import 'package:ecowaste/theme/light_theme.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:flutter/material.dart';

class FullscreenContainer extends StatelessWidget {
  final Widget child;
  final bool includeBottomMenu;
  final Color? backgroundColor;
  const FullscreenContainer(
      {super.key,
      required this.child,
      this.includeBottomMenu = false,
      this.backgroundColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: backgroundColor ?? Theme.of(context).appColors.greenishWhite,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: MediaQuery.of(context).size.height -
              (includeBottomMenu ? bottomMenuHeight : 0),
        ),
        child: child,
      ),
    );
  }
}
