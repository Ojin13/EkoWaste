enum ReportStatus {
  completed,
  inProgress,
}

extension ReportStatusExtension on ReportStatus {
  String get stringValue {
    switch (this) {
      case ReportStatus.inProgress:
        return 'In Progress';
      case ReportStatus.completed:
        return 'Completed';
      default:
        return '';
    }
  }
}
