import 'package:ecowaste/theme/light_theme.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:flutter/material.dart';

Future showScrollableBottomSheet({
  required BuildContext context,
  required Widget child,
  bool isDismissible = true,
  double initialSize = 0.3,
}) {
  return showModalBottomSheet(
    context: context,
    barrierColor: Colors.transparent,
    useRootNavigator: true,
    isScrollControlled: true,
    isDismissible: isDismissible,
    builder: (context) => DraggableScrollableSheet(
      snapSizes: [0.3, 0.6],
      snap: true,
      initialChildSize: initialSize,
      minChildSize: 0.3,
      maxChildSize: 0.6,
      expand: false,
      builder: (context, scrollController) {
        return SingleChildScrollView(
          physics: ClampingScrollPhysics(),
          controller: scrollController,
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).appColors.greenishWhite,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ), // Apply dynamic padding
            child: child,
          ),
        );
      },
    ),
  );
}
