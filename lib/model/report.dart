import 'package:ecowaste/enums/report_status.dart';
import 'package:ecowaste/model/database_entity.dart';
import 'package:json_annotation/json_annotation.dart';

part 'report.g.dart';

// Run 'dart run build_runner build' to generate the report.g.dart file
@JsonSerializable(explicitToJson: true, includeIfNull: false)
class Report extends DatabaseEntity {
  final String? reportAssessment;
  final ReportStatus status;
  final String dumpId;
  final String? reviewerId;
  final DateTime? assessmentDate;
  final int assessedCleanupScope;
  final int reward;

  factory Report.fromJson(Map<String, dynamic> json) => _$ReportFromJson(json);

  Map<String, dynamic> toJson() => _$ReportToJson(this);

  const Report({
    required super.id,
    required super.name,
    required super.createdByUser,
    required super.createdDate,
    required super.description,
    required this.status,
    required this.dumpId,
    this.reportAssessment,
    this.reviewerId,
    this.assessmentDate,
    this.reward = 0,
    this.assessedCleanupScope = 1,
    super.imageIds = const {},
  });

  // This is used for skeletonizer
  Report.empty()
      : reportAssessment = '',
        reviewerId = null,
        assessmentDate = null,
        status = ReportStatus.waiting,
        dumpId = '',
        assessedCleanupScope = 1,
        reward = 0,
        super(
            id: '',
            name: '',
            imageIds: {},
            createdByUser: '',
            createdDate: DateTime.now(),
            description: '');

  @override
  Report copyWith(
      {String? id,
      String? name,
      String? createdByUser,
      DateTime? createdDate,
      Set<String>? imageIds,
      String? reportAssessment,
      String? description,
      ReportStatus? status,
      String? dumpId,
      String? reviewerId,
      DateTime? assessmentDate,
      int? reward,
      int? assessedCleanupScope}) {
    return Report(
      id: id ?? this.id,
      name: name ?? this.name,
      createdByUser: createdByUser ?? this.createdByUser,
      imageIds: imageIds ?? this.imageIds,
      reportAssessment: reportAssessment ?? this.reportAssessment,
      description: description ?? this.description,
      status: status ?? this.status,
      dumpId: dumpId ?? this.dumpId,
      reviewerId: reviewerId ?? this.reviewerId,
      assessmentDate: assessmentDate ?? this.assessmentDate,
      createdDate: createdDate ?? this.createdDate,
      reward: reward ?? this.reward,
      assessedCleanupScope: assessedCleanupScope ?? this.assessedCleanupScope,
    );
  }
}
