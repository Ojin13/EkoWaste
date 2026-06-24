import 'package:ecowaste/model/database_entity.dart';
import 'package:json_annotation/json_annotation.dart';

part 'material_info.g.dart';

// Run 'dart run build_runner build' to generate the material_info.g.dart file
@JsonSerializable(explicitToJson: true, includeIfNull: false)
class MaterialInfo extends DatabaseEntity {
  final String decompositionTime;
  final String waterLitersToProduce;
  final int radiationLevel;
  final int environmentToxicity;
  final String carbonFootprint;
  final String usage;

  factory MaterialInfo.fromJson(Map<String, dynamic> json) =>
      _$MaterialInfoFromJson(json);

  Map<String, dynamic> toJson() => _$MaterialInfoToJson(this);

  const MaterialInfo({
    required super.id,
    required super.name,
    required super.createdByUser,
    required super.createdDate,
    required super.description,
    required this.decompositionTime,
    required this.waterLitersToProduce,
    required this.radiationLevel,
    required this.environmentToxicity,
    required this.carbonFootprint,
    required this.usage,
    super.imageIds = const {},
  });

  @override
  MaterialInfo copyWith({
    String? id,
    String? name,
    String? createdByUser,
    Set<String>? imageIds,
    String? description,
    DateTime? createdDate,
    String? decompositionTime,
    String? waterLitersToProduce,
    int? radiationLevel,
    int? environmentToxicity,
    String? carbonFootprint,
    String? usage,
  }) {
    return MaterialInfo(
      id: id ?? this.id,
      name: name ?? this.name,
      createdByUser: createdByUser ?? this.createdByUser,
      imageIds: imageIds ?? this.imageIds,
      description: description ?? this.description,
      createdDate: createdDate ?? this.createdDate,
      decompositionTime: decompositionTime ?? this.decompositionTime,
      waterLitersToProduce: waterLitersToProduce ?? this.waterLitersToProduce,
      radiationLevel: radiationLevel ?? this.radiationLevel,
      environmentToxicity: environmentToxicity ?? this.environmentToxicity,
      carbonFootprint: carbonFootprint ?? this.carbonFootprint,
      usage: usage ?? this.usage,
    );
  }

  // This is used for skeletonizer
  MaterialInfo.empty()
      : decompositionTime = '',
        waterLitersToProduce = '',
        radiationLevel = 0,
        environmentToxicity = 0,
        carbonFootprint = '',
        usage = '',
        super(
          id: '',
          name: '',
          imageIds: {},
          createdByUser: '',
          createdDate: DateTime.now(),
          description: '',
        );
}
