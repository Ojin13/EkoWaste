import 'dart:typed_data';

import 'package:json_annotation/json_annotation.dart';

part 'image_data.g.dart';

// Run 'dart run build_runner build' to generate file
@JsonSerializable(explicitToJson: true, includeIfNull: false)
class ImageData {
  final String id;
  final String uploadedByUser;
  final DateTime uploadedDate;

  @JsonKey(includeFromJson: false, includeToJson: false)
  final String? imageUrl;

  @JsonKey(includeFromJson: false, includeToJson: false)
  final String? imageLocalPath;

  factory ImageData.fromJson(Map<String, dynamic> json) =>
      _$ImageDataFromJson(json);

  Map<String, dynamic> toJson() => _$ImageDataToJson(this);

  ImageData({
    required this.id,
    required this.uploadedByUser,
    required this.uploadedDate,
    this.imageUrl,
    this.imageLocalPath,
  });

  ImageData copyWith({
    String? id,
    String? uploadedByUser,
    DateTime? uploadedDate,
    String? imageLocalPath,
    String? imageUrl,
  }) {
    return ImageData(
      id: id ?? this.id,
      uploadedByUser: uploadedByUser ?? this.uploadedByUser,
      uploadedDate: uploadedDate ?? this.uploadedDate,
      imageLocalPath: imageLocalPath ?? this.imageLocalPath,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}
