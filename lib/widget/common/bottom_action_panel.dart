import 'package:ecowaste/theme/theme_extension.dart';
import 'package:flutter/material.dart';
import '../../theme/light_theme.dart';

class BottomActionPanel extends StatelessWidget {
  final List<Widget> children;
  final Color? backgroundColor;
  const BottomActionPanel({
    super.key,
    required this.children,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return _buildPanel(context);
  }

  Widget _buildPanel(BuildContext context) {
    return SizedBox(
        width: MediaQuery.of(context).size.width,
        height: actionPanelHeight,
        child: Container(
          decoration: BoxDecoration(
            boxShadow: [mildBoxShadow],
            color: backgroundColor ?? Theme.of(context).appColors.baseWhite,
          ),
          padding: EdgeInsets.symmetric(vertical: 25),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: children,
          ),
        ));
  }
}
