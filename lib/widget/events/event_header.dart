import 'package:ecowaste/enums/route_names.dart';
import 'package:ecowaste/pages/users/user_listing.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:ecowaste/utils/date_time_formatter.dart';
import 'package:ecowaste/utils/string_trimmer.dart';
import 'package:ecowaste/functions/pushNamedMaterialRoute.dart';
import 'package:ecowaste/widget/buttons/transparent_button.dart';
import 'package:flutter/material.dart';

import '../../app/ioc/ioc_container.dart';
import '../../model/event.dart';
import '../../pages/events/new_event_page.dart';
import '../../service/dump_service.dart';
import '../../service/event_service.dart';
import '../../service/firebase/firebase_auth_service.dart';
import '../../theme/light_theme.dart';
import '../common/author_info_row.dart';
import '../buttons/edit_button.dart';
import '../location_list_tiles.dart';
import '../user_icon_stack.dart';

class EventHeader extends StatelessWidget {
  final Event event;
  final bool showDescriptionPreview;
  final bool showEventAuthor;
  final bool showEditButton;
  final bool allowUserListingButton;
  final _dumpService = get<DumpService>();
  final _firebaseAuthService = get<FirebaseAuthService>();
  final _eventService = get<EventService>();
  EventHeader(
      {super.key,
      required this.event,
      this.showDescriptionPreview = true,
      this.showEventAuthor = false,
      this.showEditButton = false,
      this.allowUserListingButton = true});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              DateTimeFormatter.eventDateFormat(event.eventDate),
              style: headingThree.copyWith(
                  color: Theme.of(context).appColors.baseGreen),
            ),
            if (_firebaseAuthService.currentUser?.uid == event.createdByUser &&
                showEditButton) ...[
              SizedBox(
                height: 32,
                child: EditButton(
                  buttonText: "Edit event",
                  iconOnTheLeft: true,
                  onPressed: pushRoute(context,
                      name: RouteNames.eventEditPage.toString(),
                      root: false,
                      page: NewEventPage(
                        existingEvent: event,
                      )),
                ),
              ),
            ],
          ],
        ),
        Text(StringTrimmer.trim(event.name, 30),
            style: headingOneBold.copyWith(
                color: Theme.of(context).appColors.nearBlack)),
        if (showEventAuthor) ...[
          AuthorInfoRow(
            authorId: event.createdByUser,
            authorInfoPrefix: "Event is organised by: ",
          ),
          Divider(
            color: Theme.of(context).appColors.baseGrey,
          )
        ],
        if (showDescriptionPreview) ...[
          Text(StringTrimmer.trim(event.description, 30),
              style: headingFour.copyWith(
                  color: Theme.of(context).appColors.darkGrey)),
        ],
        _buildLocationInfo(),
        _buildUsersPreview(context),
      ],
    );
  }

  Future<String> _getMeetingPoint() async {
    if (event.meetingPoint.isNotEmpty) {
      return event.meetingPoint;
    }

    if (event.linkedDumpId != null) {
      final linkedDump =
          await _dumpService.getDumpStreamById(event.linkedDumpId!).first;

      if (linkedDump != null) {
        if (linkedDump.readableAddress != null) {
          if (linkedDump.readableAddress!.isNotEmpty) {
            return linkedDump.readableAddress!;
          }
        }
        return linkedDump.name;
      }
    }

    return "No meeting point found";
  }

  Widget _buildLocationInfo() {
    return FutureBuilder(
      future: _getMeetingPoint(),
      builder: (context, snapshot) {
        return LocationListTiles(
          readableAddress: snapshot.hasData ? snapshot.data : "",
        );
      },
    );
  }

  Widget _buildUsersPreview(BuildContext context) {
    if (allowUserListingButton) {
      return TransparentButton(
          onPressed: pushRoute(context,
              name: RouteNames.userListView.toString(),
              page: UserListing(
                userIdsStream:
                    _eventService.getEventParticipantIdsStream(event),
                title: "Event participants",
              )),
          child: _buildUserPreviewBody(context));
    }

    return _buildUserPreviewBody(context);
  }

  Widget _buildUserPreviewBody(BuildContext context) {
    return Row(
      children: [
        UserIconStack(
            userIdsStream: _eventService.getEventParticipantIdsStream(event)),
        Padding(padding: EdgeInsets.only(left: 30)),
        Text(_getIconStackText(),
            style: headingFour.copyWith(
                color: Theme.of(context).appColors.nearBlack)),
      ],
    );
  }

  String _getIconStackText() {
    bool eventAlreadyHappened = !_eventService.canStillRegisterToEvent(event);

    if (event.participantIds.length == 1) {
      if (eventAlreadyHappened) {
        return "1 person attended";
      }
      return "1 person is going";
    }

    if (eventAlreadyHappened) {
      return "${event.participantIds.length} people attended";
    }

    return "${event.participantIds.length} people are going";
  }
}
