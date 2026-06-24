// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'material_info.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MaterialInfo _$MaterialInfoFromJson(Map<String, dynamic> json) => MaterialInfo(
      id: json['id'] as String,
      name: json['name'] as String,
      createdByUser: json['createdByUser'] as String,
      createdDate: DateTime.parse(json['createdDate'] as String),
      description: json['description'] as String,
      decompositionTime: json['decompositionTime'] as String,
      waterLitersToProduce: json['waterLitersToProduce'] as String,
      radiationLevel: (json['radiationLevel'] as num).toInt(),
      environmentToxicity: (json['environmentToxicity'] as num).toInt(),
      carbonFootprint: json['carbonFootprint'] as String,
      usage: json['usage'] as String,
      imageIds: (json['imageIds'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toSet() ??
          const {},
    );

Map<String, dynamic> _$MaterialInfoToJson(MaterialInfo instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'imageIds': instance.imageIds.toList(),
      'createdByUser': instance.createdByUser,
      'createdDate': instance.createdDate.toIso8601String(),
      'decompositionTime': instance.decompositionTime,
      'waterLitersToProduce': instance.waterLitersToProduce,
      'radiationLevel': instance.radiationLevel,
      'environmentToxicity': instance.environmentToxicity,
      'carbonFootprint': instance.carbonFootprint,
      'usage': instance.usage,
    };
