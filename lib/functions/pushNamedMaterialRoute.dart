import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

Function() pushRoute(
  BuildContext context, {
  required String name,
  required Widget page,
  bool root = false,
  Object? arg,
}) {
  return () {
    Navigator.of(context, rootNavigator: root).push(MaterialPageRoute(
        settings: RouteSettings(name: name, arguments: arg),
        builder: (context) {
          return page;
        }));
  };
}

void safePopUntil(BuildContext context, String targetRouteName) {
  Navigator.popUntil(context, (route) {
    debugPrint(
        'Popping route: ${route.settings.name} while searching for $targetRouteName');
    return route.settings.name == targetRouteName || route.isFirst;
  });
}
