import 'package:ecowaste/enums/route_names.dart';
import 'package:ecowaste/pages/general/fullscreen_page_template.dart';
import 'package:ecowaste/pages/events/new_event_page.dart';
import 'package:ecowaste/service/event_service.dart';
import 'package:ecowaste/widget/events/event_search_card.dart';
import 'package:ecowaste/functions/pushNamedMaterialRoute.dart';
import 'package:flutter/material.dart';

import '../../app/ioc/ioc_container.dart';
import '../../model/event.dart';
import '../../widget/simple_search_bar.dart';

class EventListingPage extends StatefulWidget {
  const EventListingPage({super.key});

  @override
  _EventListingPageState createState() => _EventListingPageState();
}

class _EventListingPageState extends State<EventListingPage> {
  final _eventService = get<EventService>();
  List<Event> _events = [];
  List<Event> _filteredEvents = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_filterEvents);
    _getEventList().listen((events) {
      if (mounted) {
        setState(() {
          _events = events;
          _filteredEvents = events;
        });
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FullscreenPageTemplate(
        appBarActions: [_buildNewEventButton()],
        appBarTitle: 'Upcoming Events',
        body: Column(
          children: [
            SimpleSearchBar(
              hint: "Search events ...",
              searchController: _searchController,
            ),
            SizedBox(height: 20),
            for (Event event in _filteredEvents) ...[
              EventSearchCard(
                currentEventStream: _eventService.getEventStreamById(event.id),
              ),
              SizedBox(height: 20),
            ],
          ],
        ));
  }

  void _filterEvents() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredEvents = _events.where((event) {
        return event.name.toLowerCase().contains(query) ||
            event.description.toLowerCase().contains(query);
      }).toList();
    });
  }

  Stream<List<Event>> _getEventList() {
    return _eventService.eventsStream;
  }

  Widget _buildNewEventButton() {
    return TextButton(
        onPressed: pushRoute(context,
            name: RouteNames.eventEditPage.toString(),
            root: true,
            page: NewEventPage()),
        child: Row(
          children: [
            Text("New event"),
            SizedBox(width: 5),
            Icon(
              Icons.add,
              size: 25,
            )
          ],
        ));
  }
}
