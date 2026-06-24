import 'package:ecowaste/enums/entity_types.dart';
import 'package:ecowaste/service/firebase/firebase_auth_service.dart';
import 'package:ecowaste/service/firebase/firebase_firestore_service.dart';
import 'package:rxdart/rxdart.dart';
import '../app/ioc/ioc_container.dart';
import '../model/event.dart';
import 'firebase/firebase_storage_service.dart';

const _collectionName = 'events';

class EventService {
  final FirebaseStorageService _firebaseStorage = get<FirebaseStorageService>();
  final FirebaseAuthService _firebaseAuthService = get<FirebaseAuthService>();
  final FirestoreService<Event> _firestoreService = FirestoreService<Event>(
    collectionName: _collectionName,
    fromJson: (json) => Event.fromJson(json),
    toJson: (event) => event.toJson(),
  );

  Stream<List<Event>> get eventsStream => _firestoreService.observeDocuments();

  Future<void> createEventDocument(Event event) {
    return _firestoreService.addDocument(event, event.id);
  }

  Future<void> updateEventDocument(Event event) {
    return _firestoreService.updateDocumentById(event, event.id);
  }

  Future<void> deleteEventDocument(String eventId) {
    return _firestoreService.deleteDocumentById(eventId);
  }

  Stream<Event?> getEventStreamById(String eventId) {
    return _firestoreService.observeDocument(eventId);
  }

  Future<void> deleteEvent(String eventId) {
    _firebaseStorage.deleteImagesOnPath(
        '${_firebaseStorage.getImagePathByEntityType(EntityTypes.event)}/$eventId');
    return deleteEventDocument(eventId);
  }

  Future<void> registerToEvent(Event event) {
    Event updatedEvent;

    // If the user is already registered, remove them from the event
    if (event.participantIds.contains(_firebaseAuthService.currentUser!.uid)) {
      updatedEvent = event.copyWith(
          participantIds: {...event.participantIds}
            ..remove(_firebaseAuthService.currentUser!.uid));
      return updateEventDocument(updatedEvent);
    }

    // If the user is not registered, add them to the event
    updatedEvent = event.copyWith(participantIds: {
      ...event.participantIds,
      _firebaseAuthService.currentUser!.uid
    });

    return updateEventDocument(updatedEvent);
  }

  Stream<List<String>> getEventParticipantIdsStream(Event searchedEvent) {
    return eventsStream.switchMap((events) {
      final event = events.firstWhere((event) => event.id == searchedEvent.id);
      return BehaviorSubject.seeded(event.participantIds.toList());
    });
  }

  bool isUserRegisteredToEvent(Event event) {
    return event.participantIds.contains(_firebaseAuthService.currentUser!.uid);
  }

  bool canStillRegisterToEvent(Event event) {
    // This allows the user to register to the event even if it has already started (up to maxDelayInHours hours after the start)
    int maxRegistrationDelayInHours = 12;
    return !event.eventDate.isBefore(
        DateTime.now().add(Duration(hours: -maxRegistrationDelayInHours)));
  }
}
