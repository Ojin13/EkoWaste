import 'package:flutter/material.dart';

class TransparentButton extends StatelessWidget {
  final Function onPressed;
  final Widget child;
  final bool borderRadius;
  const TransparentButton(
      {super.key,
      required this.onPressed,
      required this.child,
      this.borderRadius = true});

  // This Widget is used when we want to preserve a click wave effect
  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.all(0),
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(borderRadius ? 10 : 0)),
        ),
        onPressed: () => onPressed(),
        child: child);
  }
}
