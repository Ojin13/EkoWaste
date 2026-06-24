// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'image_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ImageData _$ImageDataFromJson(Map<String, dynamic> json) => ImageData(
      id: json['id'] as String,
      uploadedByUser: json['uploadedByUser'] as String,
      uploadedDate: DateTime.parse(json['uploadedDate'] as String),
    );

Map<String, dynamic> _$ImageDataToJson(ImageData instance) => <String, dynamic>{
      'id': instance.id,
      'uploadedByUser': instance.uploadedByUser,
      'uploadedDate': instance.uploadedDate.toIso8601String(),
    };
