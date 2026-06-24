import 'package:ecowaste/theme/light_theme.dart';
import 'package:flutter/material.dart';

class EditButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool iconOnTheLeft;
  final String buttonText;
  const EditButton(
      {super.key,
      required this.onPressed,
      this.iconOnTheLeft = false,
      this.buttonText = "Edit"});

  @override
  Widget build(BuildContext context) {
    return TextButton(
        onPressed: onPressed,
        child: Row(
          children: [
            if (iconOnTheLeft) ...[
              Icon(Icons.edit, size: 18),
              SizedBox(width: 5),
            ],
            Text(
              buttonText,
              style: headingFour,
            ),
            if (!iconOnTheLeft) ...[
              SizedBox(width: 5),
              Icon(Icons.edit, size: 18),
            ]
          ],
        ));
  }
}
