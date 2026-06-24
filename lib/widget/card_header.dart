import 'package:ecowaste/theme/light_theme.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:flutter/material.dart';

const double _handleHeight = 5;
const double _handleWidth = 80;
const double _iconSize = 30;

class CardHeader extends StatelessWidget {
  final bool showHandle;
  final bool showCloseIcon;

  const CardHeader(
      {super.key, this.showHandle = true, this.showCloseIcon = true});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          if (showHandle) ...[
            _buildCardHandle(context)
          ] else ...[
            SizedBox(
              height: _handleHeight,
            )
          ],
          if (showCloseIcon) ...[
            _buildCloseIcon(context)
          ] else ...[
            SizedBox(
              height: _iconSize,
            )
          ],
        ],
      ),
    );
  }

  Widget _buildCardHandle(BuildContext context) {
    return Container(
      width: _handleWidth,
      height: _handleHeight,
      decoration: BoxDecoration(
        color: Theme.of(context).appColors.darkGrey,
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }

  Widget _buildCloseIcon(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: SizedBox(
        height: _iconSize,
        width: _iconSize,
        child: IconButton(
          padding: EdgeInsets.zero,
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(Icons.cancel_rounded,
              color: Theme.of(context).appColors.darkGrey, size: _iconSize),
        ),
      ),
    );
  }
}
