import 'package:ecowaste/enums/route_names.dart';
import 'package:ecowaste/pages/general/fullscreen_page_template.dart';
import 'package:ecowaste/pages/dumps/new_dump_page.dart';
import 'package:ecowaste/widget/common/bottom_action_panel.dart';
import 'package:ecowaste/widget/dumps/dump_action_buttons.dart';
import 'package:ecowaste/widget/dumps/dump_card.dart';
import 'package:ecowaste/functions/pushNamedMaterialRoute.dart';
import 'package:ecowaste/widget/common/skeletonizer_template.dart';
import 'package:flutter/material.dart';
import '../../app/ioc/ioc_container.dart';
import '../../model/dump.dart';
import '../../service/dump_service.dart';
import '../../service/firebase/firebase_auth_service.dart';
import '../../widget/buttons/edit_button.dart';

class DumpPage extends StatelessWidget {
  final Dump dump;
  final _dumpService = get<DumpService>();
  final _firebaseAuthService = get<FirebaseAuthService>();
  DumpPage({super.key, required this.dump});
  @override
  Widget build(BuildContext context) {
    return FullscreenPageTemplate(
      appBarActions: _buildAppBarActions(context, dump),
      includePadding: false,
      bottomActionMenu: BottomActionPanel(
        children: [DumpActionButtons(dump: dump)],
      ),
      body: StreamBuilder(
          stream: _dumpService.getDumpStreamById(dump.id),
          builder: (context, snapshot) {
            return _buildDumpPage(context, snapshot);
          }),
    );
  }

  Widget _buildDumpPage(BuildContext context, AsyncSnapshot<Dump?> snapshot) {
    bool isLoading = !snapshot.hasData;
    Dump dump = isLoading ? Dump.empty() : snapshot.data!;

    return SkeletonizerTemplate(
      isLoading: isLoading,
      animateLoad: false,
      child: DumpCard(dump: dump, showHeader: false, extraPadding: true),
    );
  }

  Widget _buildEditDumpButton(BuildContext context, Dump dump) {
    return StreamBuilder(
        stream: _dumpService.getDumpStreamById(dump.id),
        builder: (context, snapshot) {
          return EditButton(
              onPressed: pushRoute(context,
                  name: RouteNames.dumpEditPage.toString(),
                  root: true,
                  page: NewDumpPage(
                    currentLatitude: dump.position.latitude,
                    currentLongitude: dump.position.longitude,
                    existingDump: snapshot.hasData ? snapshot.data : dump,
                  )));
        });
  }

  List<Widget> _buildAppBarActions(BuildContext context, Dump dump) {
    List<Widget> actions = [];

    if (dump.createdByUser == _firebaseAuthService.currentUser!.uid) {
      actions.add(_buildEditDumpButton(context, dump));
    }

    return actions;
  }
}
