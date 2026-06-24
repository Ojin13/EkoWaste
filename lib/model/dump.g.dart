// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dump.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Dump _$DumpFromJson(Map<String, dynamic> json) => Dump(
      id: json['id'] as String,
      name: json['name'] as String,
      createdByUser: json['createdByUser'] as String,
      createdDate: DateTime.parse(json['createdDate'] as String),
      description: json['description'] as String,
      position:
          LatLngConverter.fromJSON(json['position'] as Map<String, dynamic>),
      terrainDifficulty: (json['terrainDifficulty'] as num?)?.toInt() ?? 1,
      areaSize: (json['areaSize'] as num?)?.toInt() ?? 1,
      readableAddress: json['readableAddress'] as String?,
      isBin: json['isBin'] as bool? ?? false,
      binType: $enumDecodeNullable(_$EntityTypesEnumMap, json['binType']) ??
          EntityTypes.glassBin,
      linkedCleanupReports: (json['linkedCleanupReports'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toSet() ??
          const {},
      materialIds: (json['materialIds'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toSet() ??
          const {},
      imageIds: (json['imageIds'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toSet() ??
          const {},
    );

Map<String, dynamic> _$DumpToJson(Dump instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'imageIds': instance.imageIds.toList(),
      'createdByUser': instance.createdByUser,
      'createdDate': instance.createdDate.toIso8601String(),
      'areaSize': instance.areaSize,
      'terrainDifficulty': instance.terrainDifficulty,
      if (instance.readableAddress case final value?) 'readableAddress': value,
      'linkedCleanupReports': instance.linkedCleanupReports.toList(),
      'materialIds': instance.materialIds.toList(),
      'isBin': instance.isBin,
      'binType': _$EntityTypesEnumMap[instance.binType]!,
      'position': LatLngConverter.toJSON(instance.position),
    };

const _$EntityTypesEnumMap = {
  EntityTypes.dump: 'dump',
  EntityTypes.report: 'report',
  EntityTypes.event: 'event',
  EntityTypes.eduCard: 'eduCard',
  EntityTypes.imageData: 'imageData',
  EntityTypes.user: 'user',
  EntityTypes.materialInfo: 'materialInfo',
  EntityTypes.glassBin: 'glassBin',
  EntityTypes.plasticBin: 'plasticBin',
  EntityTypes.paperBin: 'paperBin',
  EntityTypes.generalBin: 'generalBin',
};
