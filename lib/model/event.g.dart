// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Event _$EventFromJson(Map<String, dynamic> json) => Event(
      id: json['id'] as String,
      name: json['name'] as String,
      createdByUser: json['createdByUser'] as String,
      createdDate: DateTime.parse(json['createdDate'] as String),
      description: json['description'] as String,
      eventDate: DateTime.parse(json['eventDate'] as String),
      linkedDumpId: json['linkedDumpId'] as String?,
      participantIds: (json['participantIds'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toSet() ??
          const {},
      meetingPoint: json['meetingPoint'] as String? ?? '',
      imageIds: (json['imageIds'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toSet() ??
          const {},
    );

Map<String, dynamic> _$EventToJson(Event instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'imageIds': instance.imageIds.toList(),
      'createdByUser': instance.createdByUser,
      'createdDate': instance.createdDate.toIso8601String(),
      'eventDate': instance.eventDate.toIso8601String(),
      'participantIds': instance.participantIds.toList(),
      if (instance.linkedDumpId case final value?) 'linkedDumpId': value,
      'meetingPoint': instance.meetingPoint,
    };
