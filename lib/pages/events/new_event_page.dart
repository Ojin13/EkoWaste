import 'package:ecowaste/enums/entity_types.dart';
import 'package:ecowaste/enums/route_names.dart';
import 'package:ecowaste/pages/events/event_listing_page.dart';
import 'package:ecowaste/pages/general/fullscreen_page_template.dart';
import 'package:ecowaste/service/event_service.dart';
import 'package:ecowaste/theme/light_theme.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:ecowaste/widget/common/author_info_row.dart';
import 'package:ecowaste/widget/buttons/close_icon.dart';
import 'package:ecowaste/functions/confirmation_dialog.dart';
import 'package:ecowaste/widget/input_field.dart';
import 'package:ecowaste/widget/linked_dump_panel.dart';
import 'package:ecowaste/functions/pushNamedMaterialRoute.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../../app/ioc/ioc_container.dart';
import '../../enums/snackbar_types.dart';
import '../../model/event.dart';
import '../../service/firebase/firebase_auth_service.dart';
import '../../service/firebase/firebase_storage_service.dart';
import '../../service/user_service.dart';
import '../../widget/common/bottom_action_panel.dart';
import '../../widget/images/image_upload_preview.dart';
import '../../functions/notification_snackbar.dart';
import '../dumps/dump_list_view.dart';

class NewEventPage extends StatefulWidget {
  final Function? onSubmit;
  final Event? existingEvent;
  const NewEventPage({super.key, this.onSubmit, this.existingEvent});

  @override
  _NewEventPageState createState() => _NewEventPageState();
}

class _NewEventPageState extends State<NewEventPage> {
  final _eventService = get<EventService>();
  final _authService = get<FirebaseAuthService>();
  final _firebaseStorage = get<FirebaseStorageService>();
  final _userService = get<UserService>();
  late Event newEvent;

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _readableAddressController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    newEvent = _createTempNewEvent();
  }

  @override
  Widget build(BuildContext context) {
    return FullscreenPageTemplate(
      bottomActionMenu: _buildBottomActionButtons(),
      appBarLeading: CloseIcon(),
      body: _buildPage(),
    );
  }

  Widget _buildBottomActionButtons() {
    return BottomActionPanel(
      children: [_buildSubmitButton()],
      backgroundColor: Theme.of(context).appColors.chipGreen,
    );
  }

  Widget _buildPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ..._buildNewEventHeader(),
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildNameInput(),
              _buildDescInput(),
              _buildMeetPointInput(),
              _buildTimeSelector(),
              _buildEventGallery(),
              _buildDumpSelector(),
            ],
          ),
        ),
        SizedBox(height: 25.0),
        // _buildSubmitButton()
      ],
    );
  }

  Event _createTempNewEvent() {
    if (widget.existingEvent != null) {
      return widget.existingEvent!;
    }

    Event newEvent = Event(
        name: '',
        description: '',
        createdByUser: _authService.currentUser!.uid,
        id: Uuid().v4(),
        createdDate: DateTime.now(),
        eventDate: DateTime.now(),
        participantIds: {_authService.currentUser!.uid});

    return newEvent;
  }

  List<Widget> _buildNewEventHeader() {
    return [
      Text(widget.existingEvent == null ? 'Add new event' : 'Edit event',
          style: headingOneBold.copyWith(
              color: Theme.of(context).appColors.nearBlack)),
      AuthorInfoRow(
        authorId: _authService.getCurrentUserUuid(),
        authorInfoPrefix: 'by: ',
        optionalDateInfo:
            '${DateTime.now().day}.${DateTime.now().month}. ${DateTime.now().year}',
      ),
    ];
  }

  Widget _buildSubmitButton() {
    if (widget.existingEvent == null) {
      return Center(
        child: _buildCreateUpdateButton(),
      );
    } else {
      return Expanded(
          child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [_buildCreateUpdateButton(), _buildDeleteButton()],
      ));
    }
  }

  Widget _buildDumpSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LinkedDumpPanel(
          currentDumpId: newEvent.linkedDumpId,
          linkFunction: pushRoute(context,
              name: RouteNames.dumpListView.toString(),
              root: true,
              page: DumpListView(
                heading: "Select dump for the event",
                onDumpSelect: (dump) {
                  setState(() {
                    newEvent = newEvent.copyWith(linkedDumpId: dump.id);
                  });
                  Navigator.pop(context);
                },
              )),
          clearFunction: () {
            setState(() {
              newEvent = newEvent.copyWith(resetLinkedDumpId: true);
            });
          },
        ),
      ],
    );
  }

  Widget _buildCreateUpdateButton() {
    return ElevatedButton.icon(
        style: ElevatedButton.styleFrom(padding: EdgeInsets.all(10)),
        onPressed: () {
          if (_formKey.currentState!.validate()) {
            if (widget.onSubmit != null) {
              widget.onSubmit!(newEvent);
            }
            if (widget.existingEvent == null) {
              showSnackBar(context, "Event created successfully!");
              _eventService.createEventDocument(newEvent);
            } else {
              showSnackBar(context, "Event updated successfully!");
              _eventService.updateEventDocument(newEvent);
            }

            _firebaseStorage.massUploadImages(newEvent, EntityTypes.event);

            const int pointsForNewEvent = 12;
            _userService.addExperiencePoints(
                _authService.currentUser!.uid, pointsForNewEvent);

            Navigator.pop(context);
          } else {
            showSnackBar(context, "Fill all fields.",
                type: SnackbarTypes.error);
          }
        },
        icon: Icon(
          Icons.done,
          color: Theme.of(context).appColors.greenishWhite,
          size: 20,
        ),
        label: Text(
            widget.existingEvent == null ? 'Add new Event' : 'Update event',
            style: headingFive.copyWith(
                color: Theme.of(context).appColors.greenishWhite)));
  }

  Widget _buildDeleteButton() {
    return ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
            padding: EdgeInsets.all(10),
            backgroundColor: Theme.of(context).appColors.deleteRed),
        onPressed: () {
          _showDeleteDialog();
        },
        icon: Icon(
          Icons.delete,
          color: Theme.of(context).appColors.greenishWhite,
          size: 20,
        ),
        label: Text('Delete event',
            style: headingFive.copyWith(
                color: Theme.of(context).appColors.greenishWhite)));
  }

  void _showDeleteDialog() {
    return showConfirmationDialog(
      context,
      'Delete Event',
      'Are you sure you want to delete this event?',
      'Delete',
      () {
        showSnackBar(context, "Event deleted successfully!");
        _eventService.deleteEvent(newEvent.id);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          safePopUntil(context, RouteNames.eventListView.toString());
        });
      },
    );
  }

  Widget _buildOptionalFieldHeading(String heading) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(heading,
            style: headingThree.copyWith(
                color: Theme.of(context).appColors.nearBlack)),
        Text(
          "(Optional)",
          style:
              headingFour.copyWith(color: Theme.of(context).appColors.darkGrey),
        )
      ],
    );
  }

  Widget _buildNameInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 16.0),
        Text('Name',
            style: headingThree.copyWith(
                color: Theme.of(context).appColors.nearBlack)),
        Padding(padding: EdgeInsets.only(bottom: 5)),
        InputField(
            textEditingController: _nameController,
            initialText: newEvent.name,
            hint: 'How shall we call this event',
            label: '',
            onChanged: (value) {
              newEvent = newEvent.copyWith(name: value);
            },
            maxLines: 1,
            validatorMessage: 'Please enter a name of this event'),
      ],
    );
  }

  Widget _buildDescInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 16.0),
        Text('Event description',
            style: headingThree.copyWith(
                color: Theme.of(context).appColors.nearBlack)),
        Padding(padding: EdgeInsets.only(bottom: 5)),
        InputField(
            textEditingController: _descriptionController,
            initialText: newEvent.description,
            hint:
                'Write about how many people, what to bring, where to meet etc...',
            label: '',
            onChanged: (value) {
              newEvent = newEvent.copyWith(description: value);
            },
            maxLines: 3,
            validatorMessage: 'Please enter description of this event'),
      ],
    );
  }

  Widget _buildMeetPointInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 16.0),
        _buildOptionalFieldHeading('Event meeting point'),
        Padding(padding: EdgeInsets.only(bottom: 5)),
        InputField(
            textEditingController: _readableAddressController,
            initialText: newEvent.meetingPoint,
            hint: 'Something like Street name 123',
            label: '',
            onChanged: (value) {
              newEvent = newEvent.copyWith(meetingPoint: value);
            },
            allowEmptyValue: true,
            maxLines: 1,
            validatorMessage: 'Please enter a meeting point for this event'),
      ],
    );
  }

  Widget _buildTimeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 16.0),
        Text('Event date',
            style: headingThree.copyWith(
                color: Theme.of(context).appColors.nearBlack)),
        Divider(color: Theme.of(context).appColors.baseGrey),
        SizedBox(height: 5),
        SizedBox(
          height: 100,
          width: double.infinity,
          child: CupertinoDatePicker(
            use24hFormat: true,
            initialDateTime: newEvent.eventDate,
            minimumDate: DateTime.now().isBefore(newEvent.eventDate)
                ? DateTime.now()
                : newEvent.eventDate,
            maximumDate: DateTime.now().add(Duration(days: 365 * 100)),
            mode: CupertinoDatePickerMode.dateAndTime,
            itemExtent: 40,
            onDateTimeChanged: (DateTime newDateTime) {
              setState(() {
                newEvent = newEvent.copyWith(eventDate: newDateTime);
              });
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEventGallery() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 35.0),
        _buildOptionalFieldHeading('Event images'),
        ImageUploadPreview(
            newEntity: newEvent,
            imageIdsFuture: _firebaseStorage.fetchEntityImages(
                entity: newEvent, entityType: EntityTypes.event),
            onLocalImageAdded: (Event eventWithNewImage) {
              setState(() {
                newEvent =
                    newEvent.copyWith(imageIds: eventWithNewImage.imageIds);
              });
            }),
        SizedBox(height: 16),
      ],
    );
  }
}
