import 'package:ecowaste/theme/light_theme.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

class SkeletonizerTemplate extends StatelessWidget {
  final Widget child;
  final bool isLoading;
  final bool animateLoad;
  const SkeletonizerTemplate(
      {super.key,
      required this.child,
      required this.isLoading,
      this.animateLoad = true});

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
        containersColor: Theme.of(context).appColors.baseGrey,
        enableSwitchAnimation: animateLoad,
        enabled: isLoading,
        child: child);
  }
}
