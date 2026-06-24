import 'package:ecowaste/enums/route_names.dart';
import 'package:ecowaste/functions/pushNamedMaterialRoute.dart';
import 'package:ecowaste/pages/general/fullscreen_page_template.dart';
import 'package:ecowaste/service/firebase/firebase_auth_service.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:ecowaste/widget/events/event_header.dart';
import 'package:ecowaste/widget/buttons/floating_back_button.dart';
import 'package:ecowaste/widget/common/fullscreen_container.dart';
import 'package:ecowaste/widget/images/image_gallery_wrapper.dart';
import 'package:ecowaste/widget/linked_dump_panel.dart';
import 'package:ecowaste/widget/buttons/transparent_button.dart';
import 'package:flutter/material.dart';

import '../../app/ioc/ioc_container.dart';
import '../../enums/entity_types.dart';
import '../../model/event.dart';
import '../../service/event_service.dart';
import '../../service/firebase/firebase_storage_service.dart';
import '../../theme/light_theme.dart';

class EventPage extends StatelessWidget {
  final Event event;
  final _eventService = get<EventService>();
  final _firebaseAuthService = get<FirebaseAuthService>();
  final _firebaseStorage = get<FirebaseStorageService>();
  EventPage({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    return FullscreenPageTemplate(
        includePadding: false,
        showAppBar: false,
        body: StreamBuilder(
            stream: _eventService.getEventStreamById(event.id),
            builder: (context, AsyncSnapshot<Event?> snapshot) {
              return _buildEventBody(context, snapshot);
            }));
  }

  Widget _buildEventBody(BuildContext context, AsyncSnapshot<Event?> snapshot) {
    bool isLoading = !snapshot.hasData;
    Event event = isLoading ? Event.empty() : snapshot.data!;

    return Column(
      children: [
        _buildEventGallery(context),
        Padding(
          padding: EdgeInsets.all(contentPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EventHeader(
                event: event,
                showDescriptionPreview: false,
                showEventAuthor: true,
                showEditButton: true,
              ),
              SizedBox(height: 10),
              _buildEventDescription(event, context),
              if (event.linkedDumpId != null && event.linkedDumpId != "") ...{
                SizedBox(height: 20),
                LinkedDumpPanel(
                  currentDumpId: event.linkedDumpId,
                  allowDumpSelection: false,
                  showOptionalIndicator: true,
                ),
              } else ...{
                SizedBox(height: 30),
                Text("Linked dump:",
                    style: headingThree.copyWith(
                        color: Theme.of(context).appColors.nearBlack)),
                Text("This event is not linked to any dump",
                    style: headingFour.copyWith(
                        color: Theme.of(context).appColors.darkGrey)),
              },
              SizedBox(height: 20),
              _buildActionButton(event, context),
            ],
          ),
        )
      ],
    );
  }

  Widget _buildEventDescription(Event event, BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Event information:",
            style: headingThree.copyWith(
                color: Theme.of(context).appColors.nearBlack)),
        Text(event.description,
            style: headingFour.copyWith(
                color: Theme.of(context).appColors.darkGrey)),
      ],
    );
  }

  Widget _buildEventGallery(BuildContext context) {
    return Stack(
      children: [
        ImageGalleryWrapper(
          entity: event,
          imageIdsFuture: _firebaseStorage.fetchEntityImages(
              entity: event, entityType: EntityTypes.event),
          galleryMargin: 0,
          roundedImages: false,
          allowImageSpacing: false,
          fullWidthImages: true,
          imageHeight: 350,
          snapScroll: true,
          useImageForEmptyGallery: true,
        ),
        FloatingBackButton(),
      ],
    );
  }

  Widget _buildActionButton(Event event, BuildContext context) {
    return ElevatedButton.icon(
      onPressed: event.createdByUser == _firebaseAuthService.currentUser!.uid ||
              !_eventService.canStillRegisterToEvent(event)
          ? null
          : () {
              _eventService.registerToEvent(event);
            },
      icon: _getActionButtonIcon(event, context),
      label: Text(_getActionButtonText(event),
          style: headingFour.copyWith(
              color: Theme.of(context).appColors.greenishWhite)),
      style: ElevatedButton.styleFrom(
          minimumSize: Size(double.infinity, 50),
          backgroundColor: _eventService.isUserRegisteredToEvent(event)
              ? Theme.of(context).appColors.deleteRed
              : Theme.of(context).appColors.darkGreen),
    );
  }

  String _getActionButtonText(Event event) {
    if (!_eventService.canStillRegisterToEvent(event)) {
      return 'Event registration closed';
    }

    return _eventService.isUserRegisteredToEvent(event)
        ? event.createdByUser == _firebaseAuthService.currentUser!.uid
            ? 'You cant leave own event'
            : 'Leave event'
        : 'Join event';
  }

  Icon _getActionButtonIcon(Event event, BuildContext context) {
    if (!_eventService.canStillRegisterToEvent(event)) {
      return Icon(Icons.calendar_today,
          color: Theme.of(context).appColors.greenishWhite);
    }

    return _eventService.isUserRegisteredToEvent(event)
        ? Icon(Icons.person_remove_alt_1_rounded,
            color: Theme.of(context).appColors.greenishWhite)
        : Icon(Icons.person_add_alt_rounded,
            color: Theme.of(context).appColors.greenishWhite);
  }
}
