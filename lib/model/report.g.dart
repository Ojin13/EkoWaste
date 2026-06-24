// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Report _$ReportFromJson(Map<String, dynamic> json) => Report(
      id: json['id'] as String,
      name: json['name'] as String,
      createdByUser: json['createdByUser'] as String,
      createdDate: DateTime.parse(json['createdDate'] as String),
      description: json['description'] as String,
      status: $enumDecode(_$ReportStatusEnumMap, json['status']),
      dumpId: json['dumpId'] as String,
      reportAssessment: json['reportAssessment'] as String?,
      reviewerId: json['reviewerId'] as String?,
      assessmentDate: json['assessmentDate'] == null
          ? null
          : DateTime.parse(json['assessmentDate'] as String),
      reward: (json['reward'] as num?)?.toInt() ?? 0,
      assessedCleanupScope:
          (json['assessedCleanupScope'] as num?)?.toInt() ?? 1,
      imageIds: (json['imageIds'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toSet() ??
          const {},
    );

Map<String, dynamic> _$ReportToJson(Report instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'imageIds': instance.imageIds.toList(),
      'createdByUser': instance.createdByUser,
      'createdDate': instance.createdDate.toIso8601String(),
      if (instance.reportAssessment case final value?)
        'reportAssessment': value,
      'status': _$ReportStatusEnumMap[instance.status]!,
      'dumpId': instance.dumpId,
      if (instance.reviewerId case final value?) 'reviewerId': value,
      if (instance.assessmentDate?.toIso8601String() case final value?)
        'assessmentDate': value,
      'assessedCleanupScope': instance.assessedCleanupScope,
      'reward': instance.reward,
    };

const _$ReportStatusEnumMap = {
  ReportStatus.accepted: 'accepted',
  ReportStatus.rejected: 'rejected',
  ReportStatus.waiting: 'waiting',
  ReportStatus.editing: 'editing',
};
