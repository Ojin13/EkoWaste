import 'package:ecowaste/enums/entity_types.dart';
import 'package:ecowaste/enums/route_names.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:ecowaste/widget/common/entity_preview_image.dart';
import 'package:ecowaste/widget/events/event_header.dart';
import 'package:ecowaste/functions/pushNamedMaterialRoute.dart';
import 'package:ecowaste/widget/common/rounded_container.dart';
import 'package:ecowaste/widget/common/skeletonizer_template.dart';
import 'package:flutter/material.dart';
import '../../app/ioc/ioc_container.dart';
import '../../model/event.dart';
import '../../pages/events/event_page.dart';
import '../../service/event_service.dart';
import '../../service/firebase/firebase_auth_service.dart';
import '../../theme/light_theme.dart';

class EventSearchCard extends StatelessWidget {
  final Stream<Event?> currentEventStream;
  final _eventService = get<EventService>();
  final _firebaseAuthService = get<FirebaseAuthService>();
  EventSearchCard({super.key, required this.currentEventStream});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
        stream: currentEventStream,
        builder: (context, snapshot) {
          return _buildEventCard(context, snapshot);
        });
  }

  Widget _buildEvertCardActionButtons(BuildContext context, Event event) {
    return Row(
      children: [
        Flexible(
            flex: _eventService.canStillRegisterToEvent(event) ? 4 : 1,
            child: ElevatedButton.icon(
              onPressed: pushRoute(context,
                  name: RouteNames.eventPage.toString(),
                  page: EventPage(event: event)),
              icon: Icon(
                Icons.text_snippet,
                color: Theme.of(context).appColors.greenishWhite,
              ),
              label: Text("Show details",
                  style: headingFive.copyWith(
                      color: Theme.of(context).appColors.greenishWhite)),
              style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 40)),
            )),
        if (_eventService.canStillRegisterToEvent(event)) ...[
          SizedBox(width: 10),
          Flexible(
              flex: 3,
              child: _isMyOwnEvent(event)
                  ? _buildYourEventIndicator(context)
                  : _buildJoinEventButton(context, event))
        ]
      ],
    );
  }

  Widget _buildEventCard(BuildContext context, AsyncSnapshot<Event?> snapshot) {
    double imageBorderRadius = 12;

    bool isLoading = !snapshot.hasData;
    Event event = isLoading ? Event.empty() : snapshot.data!;

    return SkeletonizerTemplate(
        isLoading: isLoading,
        child: Container(
            clipBehavior: Clip.none,
            decoration: BoxDecoration(boxShadow: [mildBoxShadow]),
            child: Card(
              clipBehavior: Clip.none,
              color: Theme.of(context).appColors.greenishWhite,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  RoundedContainer(
                    containerRadius: imageBorderRadius,
                    onlyTopRounded: true,
                    child: EntityPreviewImage(
                      entity: event,
                      entityType: EntityTypes.event,
                      width: double.infinity,
                      height: 200,
                      transitionDuration: 50,
                    ),
                  ),
                  Padding(
                      padding: const EdgeInsets.all(15.0),
                      child: Column(
                        children: [
                          EventHeader(
                            event: event,
                            allowUserListingButton: false,
                          ),
                          SizedBox(height: 10),
                          _buildEvertCardActionButtons(context, event),
                        ],
                      ))
                ],
              ),
            )));
  }

  Widget _buildJoinEventButton(BuildContext context, Event event) {
    return ElevatedButton.icon(
      onPressed: _isMyOwnEvent(event)
          ? null
          : () {
              _eventService.registerToEvent(event);
            },
      icon: _getActionButtonIcon(event, context),
      label: Text(_getActionButtonText(event),
          style: headingSix.copyWith(
              color: _eventService.isUserRegisteredToEvent(event)
                  ? Theme.of(context).appColors.greenishWhite
                  : Theme.of(context).appColors.nearBlack)),
      style: ElevatedButton.styleFrom(
          minimumSize: Size(double.infinity, 40),
          backgroundColor: _eventService.isUserRegisteredToEvent(event)
              ? Theme.of(context).appColors.deleteRed
              : Theme.of(context).appColors.baseGrey),
    );
  }

  String _getActionButtonText(Event event) {
    return _eventService.isUserRegisteredToEvent(event)
        ? "Leave event"
        : "Join event";
  }

  Icon _getActionButtonIcon(Event event, BuildContext context) {
    return Icon(
        _eventService.isUserRegisteredToEvent(event)
            ? Icons.star
            : Icons.star_border,
        color: _eventService.isUserRegisteredToEvent(event)
            ? Theme.of(context).appColors.greenishWhite
            : Theme.of(context).appColors.nearBlack);
  }

  bool _isMyOwnEvent(Event event) {
    return event.createdByUser == _firebaseAuthService.currentUser!.uid;
  }

  Widget _buildYourEventIndicator(BuildContext context) {
    return Padding(
        padding: const EdgeInsets.only(left: 18),
        child: Row(
          children: [
            Icon(Icons.star,
                color: Theme.of(context).appColors.lightGreen, size: 20),
            Padding(padding: EdgeInsets.only(left: 5)),
            Text("Your event",
                style: headingFive.copyWith(
                    color: Theme.of(context).appColors.lightGreen))
          ],
        ));
  }
}
