import 'package:ecowaste/enums/route_names.dart';
import 'package:ecowaste/pages/dumps/dump_list_view.dart';
import 'package:ecowaste/functions/pushNamedMaterialRoute.dart';
import 'package:flutter/material.dart';

class DumpListViewButton extends StatelessWidget {
  const DumpListViewButton({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      right: 0,
      child: SizedBox(
        width: 60,
        height: 60,
        child: IconButton(
          icon: Icon(Icons.list, size: 30),
          onPressed: pushRoute(context,
              page: DumpListView(), name: RouteNames.dumpListView.toString()),
        ),
      ),
    );
  }
}
