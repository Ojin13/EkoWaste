import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class MaterialCardData {
  final String valuePostfix;
  final String value;
  final String name;
  final IconData icon;

  MaterialCardData({
    required this.value,
    required this.name,
    this.icon = Icons.info,
    this.valuePostfix = '',
  });
}
