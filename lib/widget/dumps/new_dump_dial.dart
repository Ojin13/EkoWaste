import 'package:ecowaste/theme/light_theme.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';

const _actionButtonBottomPadding = 20.0;
const _actionButtonRightPadding = 20.0;

class NewDumpDial extends StatefulWidget {
  final Function onOpen;
  final Function onCancel;
  final Function onConfirm;

  const NewDumpDial(
      {super.key,
      required this.onOpen,
      required this.onConfirm,
      required this.onCancel});

  @override
  _NewDumpDialState createState() => _NewDumpDialState();
}

class _NewDumpDialState extends State<NewDumpDial> {
  bool _dialIsOpen = false;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: _actionButtonBottomPadding,
      right: _actionButtonRightPadding,
      child: SpeedDial(
        backgroundColor: Theme.of(context).appColors.darkGreen,
        spaceBetweenChildren: 15,
        renderOverlay: false,
        icon: _dialIsOpen ? Icons.close : Icons.add,
        iconTheme: IconThemeData(
            color: Theme.of(context).appColors.greenishWhite, size: 35),
        closeManually: false,
        curve: Curves.bounceIn,
        direction: SpeedDialDirection.left,
        overlayColor: Colors.black,
        overlayOpacity: 0.5,
        onOpen: () {
          setState(() {
            _dialIsOpen = true;
          });
          widget.onOpen();
        },
        onClose: () {
          setState(() {
            _dialIsOpen = false;
          });
          widget.onCancel();
        },
        children: [
          SpeedDialChild(
            shape: CircleBorder(),
            backgroundColor: Theme.of(context).appColors.greenishWhite,
            child: Icon(
              Icons.done,
              size: 30,
              color: Theme.of(context).appColors.nearBlack,
            ),
            onTap: () {
              widget.onConfirm();
            },
          ),
        ],
      ),
    );
  }
}
