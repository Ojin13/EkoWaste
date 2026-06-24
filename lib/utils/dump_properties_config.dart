import 'package:flutter/cupertino.dart';

class DumpPropertiesConfig {
  static final List<DumpProperty> dumpSizeProperties = [
    DumpProperty(1, 'Small', Icon(CupertinoIcons.circle)),
    DumpProperty(3, 'Medium', Icon(CupertinoIcons.circle)),
    DumpProperty(5, 'Large', Icon(CupertinoIcons.circle)),
  ];

  static final List<DumpProperty> terrainDifficultyProperties = [
    DumpProperty(1, 'Easy', Icon(CupertinoIcons.circle)),
    DumpProperty(3, 'Medium', Icon(CupertinoIcons.circle)),
    DumpProperty(5, 'Hard', Icon(CupertinoIcons.circle)),
  ];

  static final List<DumpMaterial> dumpMaterials = [
    DumpMaterial(1, 'Plastic'),
    DumpMaterial(2, 'Metal'),
    DumpMaterial(3, 'Glass'),
    DumpMaterial(4, 'Paper'),
    DumpMaterial(5, 'Organic'),
    DumpMaterial(6, 'Electronics'),
    DumpMaterial(7, 'Construction Debris'),
    DumpMaterial(8, 'Tires'),
    DumpMaterial(9, 'Textiles'),
    DumpMaterial(10, 'Batteries'),
    DumpMaterial(11, 'Chemicals'),
    DumpMaterial(12, 'Furniture'),
    DumpMaterial(13, 'Household Appliances'),
    DumpMaterial(14, 'Medical Waste'),
    DumpMaterial(15, 'Wood')
  ];

  static DumpMaterial getDumpMaterialById(int id) {
    return dumpMaterials.firstWhere(
      (material) => material.id == id,
      orElse: () => DumpMaterial(0, 'Unknown material'),
    );
  }
}

class DumpProperty {
  final int numericValue;
  final String stringValue;
  final Icon icon;

  DumpProperty(this.numericValue, this.stringValue, this.icon);
}

class DumpMaterial {
  final int id;
  final String name;

  DumpMaterial(this.id, this.name);
}
