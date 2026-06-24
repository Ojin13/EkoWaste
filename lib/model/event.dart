import 'package:ecowaste/model/database_entity.dart';
import 'package:json_annotation/json_annotation.dart';

part 'event.g.dart';

// Run 'dart run build_runner build' to generate the event.g.dart file
@JsonSerializable(explicitToJson: true, includeIfNull: false)
class Event extends DatabaseEntity {
  final DateTime eventDate;
  final Set<String> participantIds;
  final String? linkedDumpId;
  final String meetingPoint;

  factory Event.fromJson(Map<String, dynamic> json) => _$EventFromJson(json);

  Map<String, dynamic> toJson() => _$EventToJson(this);

  Event({
    required super.id,
    required super.name,
    required super.createdByUser,
    required super.createdDate,
    required super.description,
    required this.eventDate,
    this.linkedDumpId,
    this.participantIds = const {},
    this.meetingPoint = '',
    super.imageIds = const {},
  });

  // This is used for skeletonizer
  Event.empty()
      : eventDate = DateTime.now(),
        linkedDumpId = '',
        meetingPoint = '',
        participantIds = {},
        super(
            id: '',
            name: '',
            imageIds: {},
            createdByUser: '',
            createdDate: DateTime.now(),
            description: '');

  @override
  Event copyWith(
      {String? id,
      String? name,
      String? description,
      String? createdByUser,
      String? meetingPoint,
      DateTime? eventDate,
      DateTime? createdDate,
      Set<String>? imageIds,
      Set<String>? participantIds,
      String? linkedDumpId,
      bool resetLinkedDumpId = false}) {
    return Event(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      createdByUser: createdByUser ?? this.createdByUser,
      eventDate: eventDate ?? this.eventDate,
      meetingPoint: meetingPoint ?? this.meetingPoint,
      createdDate: createdDate ?? this.createdDate,
      imageIds: imageIds ?? this.imageIds,
      participantIds: participantIds ?? this.participantIds,
      linkedDumpId:
          linkedDumpId ?? (resetLinkedDumpId ? "" : this.linkedDumpId),
    );
  }
}
