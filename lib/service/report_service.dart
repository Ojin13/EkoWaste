import 'package:ecowaste/enums/report_status.dart';
import 'package:ecowaste/model/report.dart';
import 'package:rxdart/rxdart.dart';
import '../model/dump.dart';
import 'firebase/firebase_firestore_service.dart';

const _collectionName = 'reports';

class ReportService {
  final FirestoreService<Report> _firestoreService = FirestoreService<Report>(
    collectionName: _collectionName,
    fromJson: (json) => Report.fromJson(json),
    toJson: (report) => report.toJson(),
  );

  final List<String> cleanupScopeLabels = [
    'Small',
    'Medium',
    'Large',
    'Extra Large'
  ];

  Stream<List<Report>> get reportsStream =>
      _firestoreService.observeDocuments();

  Stream<List<Report>> getDumpReports(Dump linkedDump,
      {ReportStatus? status, bool includeWaiting = true}) {
    return reportsStream.switchMap((reports) {
      final filteredReports =
          reports.where((report) => report.dumpId == linkedDump.id).toList();

      // Return only reports with the specified status
      if (status != null) {
        return BehaviorSubject.seeded(filteredReports
            .where((report) => report.status == status)
            .toList());
      }

      // Return all reports
      if (includeWaiting) {
        return BehaviorSubject.seeded(filteredReports);
      }

      // Return all reports except the ones with status 'waiting'
      return BehaviorSubject.seeded(filteredReports
          .where((report) => report.status != ReportStatus.waiting)
          .toList());
    });
  }

  Stream<List<Report>> getAllUserReports(String userId) {
    return reportsStream.switchMap((reports) {
      final filteredReports =
          reports.where((report) => report.createdByUser == userId).toList();
      return BehaviorSubject.seeded(filteredReports);
    });
  }

  Future<void> createReportDocument(Report report) {
    return _firestoreService.addDocument(report, report.id);
  }

  Future<void> updateReportDocument(Report report) {
    return _firestoreService.updateDocumentById(report, report.id);
  }

  Future<void> deleteReportDocument(String reportId) {
    return _firestoreService.deleteDocumentById(reportId);
  }

  Stream<Report?> getReportStreamById(String reportId) {
    return _firestoreService.observeDocument(reportId);
  }

  int getReportReward(Dump dump, int assessedCleanupScope) {
    return dump.areaSize * 6 +
        dump.terrainDifficulty * 7 +
        (dump.isNew ? 10 : 0) +
        33 * assessedCleanupScope;
  }

  String getCleanupScopeLabel(int assessedCleanupScope) {
    return cleanupScopeLabels[assessedCleanupScope - 1];
  }
}
