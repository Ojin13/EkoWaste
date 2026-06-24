import 'package:flutter/material.dart';

class RoundedContainer extends StatelessWidget {
  final Widget child;
  final double containerRadius;
  final bool onlyTopRounded;
  final Color? backgroundColor;
  final EdgeInsetsGeometry? padding;

  const RoundedContainer({
    super.key,
    required this.child,
    this.containerRadius = 12,
    this.onlyTopRounded = false,
    this.backgroundColor,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: Container(
        padding: padding,
        color: backgroundColor,
        child: child,
      ),
    );
  }

  BorderRadius get borderRadius {
    if (onlyTopRounded) {
      return BorderRadius.only(
        topLeft: Radius.circular(containerRadius),
        topRight: Radius.circular(containerRadius),
      );
    }
    return BorderRadius.circular(containerRadius);
  }
}
