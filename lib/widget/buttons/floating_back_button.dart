import 'package:ecowaste/theme/theme_extension.dart';
import 'package:ecowaste/widget/buttons/transparent_button.dart';
import 'package:flutter/material.dart';

import '../../theme/light_theme.dart';

class FloatingBackButton extends StatelessWidget {
  const FloatingBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    // If there is no navigator to pop, return an empty container
    if (!Navigator.of(context).canPop()) {
      return Container();
    }

    return Positioned(
        left: 20,
        top: 50,
        child: Container(
            decoration: BoxDecoration(
              boxShadow: [mildBoxShadow],
            ),
            child: TransparentButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                      color: Theme.of(context).appColors.greenishWhite,
                      child: SizedBox(
                          width: 50,
                          height: 50,
                          child: Icon(
                            Icons.chevron_left,
                            color: Theme.of(context).appColors.nearBlack,
                            size: 35,
                          ))),
                ))));
  }
}
