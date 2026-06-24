import 'package:ecowaste/theme/theme_extension.dart';
import 'package:flutter/material.dart';

import '../../theme/light_theme.dart';
import '../../widget/common/fullscreen_container.dart';

class FullscreenPageTemplate extends StatelessWidget {
  final bool showAppBar;
  final String appBarTitle;
  final bool centerAppBarTitle;
  final bool includePadding;
  final bool includeBottomMenu;
  final Widget body;
  final List<Widget> appBarActions;
  final Widget? appBarLeading;
  final Widget? bottomActionMenu;

  const FullscreenPageTemplate({
    super.key,
    this.showAppBar = true,
    this.appBarTitle = '',
    this.centerAppBarTitle = false,
    this.includePadding = true,
    this.includeBottomMenu = true,
    this.appBarActions = const [],
    this.appBarLeading,
    this.bottomActionMenu,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: FullscreenContainer(
          includeBottomMenu: includeBottomMenu,
          child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
            return Stack(
              children: [
                SingleChildScrollView(
                  padding: _getPadding(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight -
                          (includePadding ? contentPadding * 2 : 0),
                    ),
                    child: IntrinsicHeight(
                      // Allows the content to grow beyond minHeight
                      child: body,
                    ),
                  ),
                ),
                if (bottomActionMenu != null) ...[
                  Positioned(
                    bottom: 0,
                    child: bottomActionMenu!,
                  )
                ]
              ],
            );
          })),
    );
  }

  PreferredSizeWidget? _buildAppBar(BuildContext context) {
    if (!showAppBar) {
      return null;
    }

    return AppBar(
      centerTitle: centerAppBarTitle,
      actions: appBarActions,
      leading: appBarLeading,
      title: Text(
        appBarTitle,
        style: headingOneBold.copyWith(
            color: Theme.of(context).appColors.nearBlack),
      ),
    );
  }

  EdgeInsetsGeometry _getPadding() {
    if (!includePadding) {
      return EdgeInsets.zero;
    }

    if (bottomActionMenu != null) {
      return EdgeInsets.only(
        top: contentPadding,
        left: contentPadding,
        right: contentPadding,
        bottom: actionPanelHeight + contentPadding,
      );
    }

    return EdgeInsets.all(contentPadding);
  }
}
