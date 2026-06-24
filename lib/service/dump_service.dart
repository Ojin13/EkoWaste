import 'package:ecowaste/enums/sort_by_values.dart';
import 'package:ecowaste/model/dump.dart';
import 'package:ecowaste/service/firebase/firebase_firestore_service.dart';
import 'package:ecowaste/service/position_tracker.dart';
import 'package:ecowaste/service/report_service.dart';
import 'package:ecowaste/utils/distance_counter.dart';
import 'package:rxdart/rxdart.dart';

import '../app/ioc/ioc_container.dart';
import '../enums/entity_types.dart';
import '../model/image_data.dart';
import '../model/report.dart';
import 'firebase/firebase_storage_service.dart';

const _collectionName = 'dumps';

class DumpService {
  final FirebaseStorageService _firebaseStorage = get<FirebaseStorageService>();
  final PositionTracker _positionTracker = get<PositionTracker>();
  final ReportService _reportService = get<ReportService>();
  final FirestoreService<Dump> _firestoreService = FirestoreService<Dump>(
    collectionName: _collectionName,
    fromJson: (json) => Dump.fromJson(json),
    toJson: (dump) => dump.toJson(),
  );

  Stream<List<Dump>> get dumpsStream => _firestoreService.observeDocuments();

  final BehaviorSubject<List<int>> dumpSizeFilterSubject =
      BehaviorSubject.seeded([]);
  final BehaviorSubject<List<int>> terrainDifficultyFilterSubject =
      BehaviorSubject.seeded([]);
  final BehaviorSubject<List<int>> dumpStatusFilterSubject =
      BehaviorSubject.seeded([]);
  final BehaviorSubject<double> dumpDistanceFilterSubject =
      BehaviorSubject.seeded(0);
  final BehaviorSubject<List<EntityTypes>> binTypeFilterSubject =
      BehaviorSubject.seeded([]);

  final List<String> terrainDifficultyLabels = [
    'Easy',
    'Medium',
    'Hard',
    'Very Hard',
    'Extreme'
  ];
  final List<String> dumpSizeLabels = [
    '(0-10m²)',
    '(10-25m²)',
    '(25-50m²)',
    '(50-250m²)',
    '(>250m²)'
  ];

  Stream<List<Dump>> getFilteredDumpsStream() {
    return Rx.combineLatest5<List<Dump>, List<int>, List<int>, double,
        List<EntityTypes>, List<Dump>>(
      dumpsStream,
      dumpSizeFilterSubject.stream,
      terrainDifficultyFilterSubject.stream,
      dumpDistanceFilterSubject.stream,
      binTypeFilterSubject.stream,
      (
        dumps,
        sizeFilter,
        terrainFilter,
        distanceFilter,
        binTypeFilter,
      ) {
        List<Dump> filteredDumps = dumps;

        // Apply size filter
        if (sizeFilter.isNotEmpty) {
          filteredDumps = filteredDumps
              .where((dump) => sizeFilter.contains(dump.areaSize))
              .toList();
        }

        // Apply terrain difficulty filter
        if (terrainFilter.isNotEmpty) {
          filteredDumps = filteredDumps
              .where((dump) => terrainFilter.contains(dump.terrainDifficulty))
              .toList();
        }

        // Apply distance filter
        if (distanceFilter > 0) {
          filteredDumps = filteredDumps
              .where((dump) =>
                  DistanceCounter.getDistance(
                      dump.position, _positionTracker.currentUserPosition) <=
                  distanceFilter)
              .toList();
        }

        // Apply bin type filter
        if (binTypeFilter.isNotEmpty) {
          filteredDumps = filteredDumps
              .where(
                  (dump) => binTypeFilter.contains(dump.binType) && dump.isBin)
              .toList();
        }

        return filteredDumps;
      },
    );
  }

  void resetDumpFilters() {
    dumpSizeFilterSubject.add([]);
    terrainDifficultyFilterSubject.add([]);
    dumpStatusFilterSubject.add([]);
    dumpDistanceFilterSubject.add(0);
    binTypeFilterSubject.add([]);
  }

  void toggleDumpSizeFilter(int size) {
    final currentFilter = dumpSizeFilterSubject.value;
    if (currentFilter.contains(size)) {
      currentFilter.remove(size);
    } else {
      currentFilter.add(size);
    }

    dumpSizeFilterSubject
        .add(List<int>.from(currentFilter)); // Emit updated filter list
  }

  void toggleTerrainDifficultyFilter(int difficulty) {
    final currentFilter = terrainDifficultyFilterSubject.value;
    if (currentFilter.contains(difficulty)) {
      currentFilter.remove(difficulty);
    } else {
      currentFilter.add(difficulty);
    }

    terrainDifficultyFilterSubject
        .add(List<int>.from(currentFilter)); // Emit updated filter list
  }

  void toggleBinTypeFilter(EntityTypes binType) {
    final currentFilter = binTypeFilterSubject.value;
    if (currentFilter.contains(binType)) {
      currentFilter.remove(binType);
    } else {
      currentFilter.add(binType);
    }

    binTypeFilterSubject
        .add(List<EntityTypes>.from(currentFilter)); // Emit updated filter list
  }

  Future<void> createDumpDocument(Dump dump) {
    return _firestoreService.addDocument(dump, dump.id);
  }

  Future<void> updateDumpDocument(Dump dump) {
    return _firestoreService.updateDocumentById(dump, dump.id);
  }

  Future<void> deleteDumpDocument(String dumpId) {
    return _firestoreService.deleteDocumentById(dumpId);
  }

  Stream<Dump?> getDumpStreamById(String dumpId) {
    return _firestoreService.observeDocument(dumpId);
  }

  int getNumberOfActiveFilters() {
    int activeFilters = 0;

    if (dumpSizeFilterSubject.value.isNotEmpty) {
      activeFilters++;
    }

    if (terrainDifficultyFilterSubject.value.isNotEmpty) {
      activeFilters++;
    }

    if (dumpDistanceFilterSubject.value > 0) {
      activeFilters++;
    }

    if (binTypeFilterSubject.value.isNotEmpty) {
      activeFilters++;
    }

    return activeFilters;
  }

  Future<void> deleteDump(String dumpId) {
    _firebaseStorage.deleteImagesOnPath(
        '${_firebaseStorage.getImagePathByEntityType(EntityTypes.dump)}/$dumpId');
    return deleteDumpDocument(dumpId);
  }

  Future<void> chooseAndUploadDumpImage({required Dump dump}) async {
    /*
    final newImageId = Uuid().v4();
    final filePath = '${_firebaseStorage.getImagePathByEntiyType(EntityTypes.dump)}/${dump.id}/$newImageId';
    final compressedImageFile = await selectAndCompressImage();
    if (compressedImageFile == null) {
      return;
    }
    await uploadImage(filePath, compressedImageFile);

    ImageData newImageData = _createImageDataFromLocalFile(compressedImageFile, newImageId);
    _imageDataService.cacheImageData(newImageData);
    _imageDataService.createImageDataDocument(newImageData);

    Dump updatedDump = assignLocalImageToDump(newImageData, dump);
    await updateDumpDocument(updatedDump);
     */
  }

  Dump assignLocalImageToDump(ImageData localImage, Dump dump) {
    Set<String> updatedImageIds = Set<String>.from(dump.imageIds);
    updatedImageIds.add(localImage.id);
    Dump updatedDump = dump.copyWith(imageIds: updatedImageIds);
    return updatedDump;
  }

  List<Dump> sortDumpsBy(
      List<Dump> dumps, SortByValues sortBy, bool ascendingOrder) {
    List<Dump> sortedDumps = dumps;

    switch (sortBy) {
      case SortByValues.size:
        sortedDumps = dumps..sort((a, b) => a.areaSize.compareTo(b.areaSize));
        break;
      case SortByValues.difficulty:
        sortedDumps = dumps
          ..sort((a, b) => a.terrainDifficulty.compareTo(b.terrainDifficulty));
        break;
      case SortByValues.distance:
        sortedDumps = dumps
          ..sort((a, b) => DistanceCounter.getDistance(
                  a.position, _positionTracker.currentUserPosition)
              .compareTo(DistanceCounter.getDistance(
                  b.position, _positionTracker.currentUserPosition)));
        break;
      default:
        return dumps;
    }

    if (!ascendingOrder) {
      sortedDumps = sortedDumps.reversed.toList();
    }

    return sortedDumps;
  }

  Future<Set<String>> fetchDumpAndItsReportsImages({required Dump dump}) async {
    List<Report> dumpReports = await _reportService.getDumpReports(dump).first;
    List<Future<void>> fetchFutures = [];
    Set<String> reportImageIds = {};

    for (Report report in dumpReports) {
      reportImageIds.addAll(report.imageIds);
      fetchFutures.add(_firebaseStorage.fetchEntityImages(
          entity: report, entityType: EntityTypes.report));
    }

    // Also fetch the dump images
    fetchFutures.add(_firebaseStorage.fetchEntityImages(
        entity: dump, entityType: EntityTypes.dump));

    // Wait for all fetch operations to complete (so we can fetch then in parallel)
    await Future.wait(fetchFutures);

    return reportImageIds.union(dump.imageIds);
  }
}
