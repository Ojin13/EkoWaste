import 'package:ecowaste/enums/entity_types.dart';
import 'package:ecowaste/model/database_entity.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:json_annotation/json_annotation.dart';

part 'dump.g.dart';

// Run 'dart run build_runner build' to generate the dump.g.dart file
@JsonSerializable(explicitToJson: true, includeIfNull: false)
class Dump extends DatabaseEntity {
  final int areaSize;
  final int terrainDifficulty;
  final String? readableAddress;
  final Set<String> linkedCleanupReports;

  final Set<int> materialIds;

  final bool isBin;
  final EntityTypes binType;

  @JsonKey(fromJson: LatLngConverter.fromJSON, toJson: LatLngConverter.toJSON)
  final LatLng position;

  @JsonKey(includeFromJson: false, includeToJson: false)
  final String? markerId;

  factory Dump.fromJson(Map<String, dynamic> json) => _$DumpFromJson(json);

  Map<String, dynamic> toJson() => _$DumpToJson(this);

  Dump({
    required super.id,
    required super.name,
    required super.createdByUser,
    required super.createdDate,
    required super.description,
    required this.position,
    this.terrainDifficulty = 1,
    this.areaSize = 1,
    this.markerId,
    this.readableAddress,
    this.isBin = false,
    this.binType = EntityTypes.glassBin,
    this.linkedCleanupReports = const {},
    this.materialIds = const {},
    super.imageIds = const {},
  }) {
    assert(terrainDifficulty >= 1 && terrainDifficulty <= 5);
    assert(areaSize >= 1 && areaSize <= 5);
  }

  // This is used for skeletonizer
  Dump.empty()
      : position = LatLng(0, 0),
        terrainDifficulty = 1,
        areaSize = 1,
        markerId = '',
        readableAddress = '',
        linkedCleanupReports = {},
        isBin = false,
        binType = EntityTypes.glassBin,
        materialIds = {},
        super(
            id: '',
            name: '',
            imageIds: {},
            createdByUser: '',
            createdDate: DateTime.now(),
            description: '');

  @override
  Dump copyWith(
      {String? id,
      String? markerId,
      String? name,
      String? description,
      String? createdByUser,
      LatLng? position,
      Set<String>? imageIds,
      String? readableAddress,
      int? terrainDifficulty,
      int? areaSize,
      DateTime? createdDate,
      bool? isBin,
      EntityTypes? binType,
      Set<int>? materialIds,
      Set<String>? linkedCleanupReports}) {
    return Dump(
        name: name ?? this.name,
        description: description ?? this.description,
        position: position ?? this.position,
        createdByUser: createdByUser ?? this.createdByUser,
        markerId: markerId ?? this.markerId,
        id: id ?? this.id,
        imageIds: imageIds ?? this.imageIds,
        readableAddress: readableAddress ?? this.readableAddress,
        terrainDifficulty: terrainDifficulty ?? this.terrainDifficulty,
        areaSize: areaSize ?? this.areaSize,
        createdDate: createdDate ?? this.createdDate,
        isBin: isBin ?? this.isBin,
        binType: binType ?? this.binType,
        materialIds: materialIds ?? this.materialIds,
        linkedCleanupReports:
            linkedCleanupReports ?? this.linkedCleanupReports);
  }
}

// Google Maps LatLng type requires a custom converter
class LatLngConverter {
  static LatLng fromJSON(Map<String, dynamic> json) {
    return LatLng(json['latitude'], json['longitude']);
  }

  static Map<String, dynamic> toJSON(LatLng object) {
    return {'latitude': object.latitude, 'longitude': object.longitude};
  }
}
