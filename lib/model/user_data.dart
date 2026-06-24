import 'package:ecowaste/model/database_entity.dart';
import 'package:json_annotation/json_annotation.dart';

part 'user_data.g.dart';

// Run 'dart run build_runner build' to generate the user.g.dart file
@JsonSerializable(explicitToJson: true, includeIfNull: false)
class UserData extends DatabaseEntity {
  final int experiencePoints;
  final String email;
  final String bio;
  final String profilePicture;
  final String backgroundPicture;

  factory UserData.fromJson(Map<String, dynamic> json) =>
      _$UserDataFromJson(json);

  Map<String, dynamic> toJson() => _$UserDataToJson(this);

  const UserData({
    required super.id,
    required super.name,
    required super.createdByUser,
    required super.createdDate,
    required super.description,
    this.experiencePoints = 0,
    this.email = '',
    this.bio = '',
    this.profilePicture = '',
    this.backgroundPicture = '',
  });

  // This is used for skeletonizer
  UserData.empty()
      : experiencePoints = 0,
        email = '',
        bio = '',
        profilePicture = '',
        backgroundPicture = '',
        super(
          id: '',
          name: '',
          imageIds: {},
          createdByUser: '',
          createdDate: DateTime.now(),
          description: '',
        );

  @override
  UserData copyWith(
      {String? id,
      String? name,
      String? createdByUser,
      DateTime? createdDate,
      Set<String>? imageIds,
      String? reportAssessment,
      String? description,
      int? experiencePoints,
      String? email,
      String? bio,
      String? profilePicture,
      String? backgroundPicture}) {
    return UserData(
      id: id ?? this.id,
      name: name ?? this.name,
      createdByUser: createdByUser ?? this.createdByUser,
      description: description ?? this.description,
      createdDate: createdDate ?? this.createdDate,
      experiencePoints: experiencePoints ?? this.experiencePoints,
      email: email ?? this.email,
      bio: bio ?? this.bio,
      profilePicture: profilePicture ?? this.profilePicture,
      backgroundPicture: backgroundPicture ?? this.backgroundPicture,
    );
  }
}
