import 'dart:async';

import 'package:ecowaste/enums/entity_types.dart';
import 'package:ecowaste/enums/map_modes.dart';
import 'package:ecowaste/enums/route_names.dart';
import 'package:ecowaste/model/dump.dart';
import 'package:ecowaste/pages/dumps/new_dump_page.dart';
import 'package:ecowaste/service/dump_service.dart';
import 'package:ecowaste/functions/widget_to_map_icon.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:ecowaste/widget/common/bottom_action_panel.dart';
import 'package:ecowaste/widget/dumps/dump_action_buttons.dart';
import 'package:ecowaste/widget/dumps/dump_card.dart';
import 'package:ecowaste/widget/map_search_bar.dart';
import 'package:ecowaste/widget/dumps/new_dump_dial.dart';
import 'package:ecowaste/functions/show_scrollable_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../app/ioc/ioc_container.dart';
import '../../service/position_tracker.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => MapPageState();
}

class MapPageState extends State<MapPage> {
  final Completer<GoogleMapController> _controller =
      Completer<GoogleMapController>();
  final _dumpService = get<DumpService>();
  final _positionTracker = get<PositionTracker>();
  final Set<Marker> _markers = {};
  final Set<Dump> _dumps = {};
  double currentCameraLatitude = 0;
  double currentCameraLongitude = 0;
  bool _dumpCardOpen = false;
  MapModes _mapMode = MapModes.browsing;

  @override
  void initState() {
    super.initState();
    _dumpService.getFilteredDumpsStream().listen((dumps) {
      setStateIfMounted(() {
        _dumps.clear();
        _removeFilteredMarkers(dumps);
        for (var dump in dumps) {
          _initDump(dump);
        }
      });
    });

    _snapToUserPosition();
  }

  void _removeFilteredMarkers(List<Dump> dumps) {
    final markersToRemove = <Marker>{};

    for (Marker marker in _markers) {
      bool keepMarker = false;

      for (Dump dump in dumps) {
        if (marker.markerId.value == _getMarkerIdByDump(dump)) {
          keepMarker = true;
          break;
        }
      }

      if (!keepMarker) {
        markersToRemove.add(marker);
      }
    }

    for (Marker marker in markersToRemove) {
      _markers.remove(marker);
    }
  }

  @override
  void dispose() {
    super.dispose();
    _controller.future.then((controller) {
      controller.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        _buildMapZone(),
        _buildMapSearchBar(),
        _buildNewDumpButton(),
        _buildMyLocationButton(),
        if (_mapMode == MapModes.addingDump) _buildMapCenterIndicator(),
      ],
    );
  }

  CameraPosition _getCameraPosition() {
    return CameraPosition(
      target: _positionTracker.currentUserPosition,
      zoom: 0,
    );
  }

  void _snapToDump(Dump dump) async {
    final GoogleMapController controller = await _controller.future;
    controller.animateCamera(CameraUpdate.newCameraPosition(
      CameraPosition(
        target: dump.position,
        zoom: 15,
      ),
    ));
  }

  String _getMarkerIdByDump(Dump dump) {
    return dump.position.toString();
  }

  void _snapToUserPosition() async {
    final GoogleMapController controller = await _controller.future;
    _positionTracker.getNewPosition().then((position) {
      controller.animateCamera(CameraUpdate.newCameraPosition(
        CameraPosition(
          target: position,
          zoom: 15,
        ),
      ));
    });
  }

  Widget _buildMapZone() {
    return GoogleMap(
        key: const ValueKey('google_map'),
        zoomControlsEnabled: false,
        myLocationButtonEnabled: false,
        myLocationEnabled: true,
        markers: _markers,
        mapType: MapType.normal,
        initialCameraPosition: _getCameraPosition(),
        onMapCreated: (GoogleMapController controller) {
          if (!_controller.isCompleted) {
            _controller.complete(controller);
          }
        },
        onCameraMove: (cameraPosition) {
          setStateIfMounted(() {
            currentCameraLongitude = cameraPosition.target.longitude;
            currentCameraLatitude = cameraPosition.target.latitude;
          });
        });
  }

  Widget _buildMapCenterIndicator() {
    const double customMarkerIconOffset = 55;

    return Center(
        child: Container(
      margin: EdgeInsets.only(bottom: customMarkerIconOffset),
      child: Icon(Icons.location_on, color: Colors.red, size: 40),
    ));
  }

  Widget _buildMapSearchBar() {
    return MapSearchBar(
      dumps: _dumps.toList(),
      onSelected: (Dump dump) {
        _snapToDump(dump);
        _triggerDumpCard(dump);
      },
    );
  }

  Widget _buildNewDumpButton() {
    return NewDumpDial(onOpen: () {
      setStateIfMounted(() {
        _mapMode = MapModes.addingDump;
      });
    }, onConfirm: () {
      Navigator.of(context, rootNavigator: true)
          .push(
        MaterialPageRoute(
            settings: RouteSettings(name: RouteNames.dumpEditPage.toString()),
            builder: (context) => NewDumpPage(
                  currentLatitude: currentCameraLatitude,
                  currentLongitude: currentCameraLongitude,
                  onSubmit: (Dump newDump) {
                    _initDump(newDump);
                  },
                )),
      )
          .then((value) {
        _mapMode = MapModes.browsing;
      });
    }, onCancel: () {
      setStateIfMounted(() {
        _mapMode = MapModes.browsing;
      });
    });
  }

  Future<void> _initDump(Dump dump) async {
    Marker newMarker = await _addMarker(dump);
    dump = dump.copyWith(markerId: newMarker.markerId.value);

    setStateIfMounted(() {
      _dumps.add(dump);
    });
  }

  Future<BitmapDescriptor> getCustomIcon(Dump dump) async {
    return SizedBox(
      height: 35,
      width: 35,
      child: Image.asset(_getIconPathByDump(dump)),
    ).toBitmapDescriptor();
  }

  String _getIconPathByDump(Dump dump) {
    if (dump.isBin) {
      if (dump.binType == EntityTypes.glassBin) {
        return 'lib/assets/images/glass_bin_marker.png';
      } else if (dump.binType == EntityTypes.plasticBin) {
        return 'lib/assets/images/plastic_bin_marker.png';
      } else if (dump.binType == EntityTypes.paperBin) {
        return 'lib/assets/images/paper_bin_marker.png';
      }
    }

    return 'lib/assets/images/dump_marker.png';
  }

  Future<Marker> _addMarker(Dump dump) async {
    // Check if marker already exists
    for (Marker marker in _markers) {
      if (marker.markerId.value == dump.markerId) {
        return marker;
      }
    }

    MarkerId newMarkerId = MarkerId(_getMarkerIdByDump(dump));
    Marker newMarker = Marker(
        markerId: newMarkerId,
        position: dump.position,
        icon: await getCustomIcon(dump),
        onTap: () {
          _controller.future.then((controller) async {
            double currentZoom = await controller.getZoomLevel();
            controller.animateCamera(CameraUpdate.newCameraPosition(
              CameraPosition(target: dump.position, zoom: currentZoom),
            ));
          });
          _triggerDumpCard(dump);
        });

    setStateIfMounted(() {
      _markers.add(newMarker);
    });

    return newMarker;
  }

  void _triggerDumpCard(Dump dump) {
    if (_dumpCardOpen == false) {
      setStateIfMounted(() {
        _dumpCardOpen = true;
      });

      showScrollableBottomSheet(
        context: context,
        child: StreamBuilder<Dump?>(
          stream: _dumpService.getDumpStreamById(dump.id),
          builder: (context, snapshot) {
            return DumpCard(
              dump: snapshot.data ?? dump,
              showAllInfo: false,
            );
          },
        ),
      ).whenComplete(() {
        setStateIfMounted(() {
          // This delay is needed as clicking on the marker while bottom sheet is open also triggers auto closing of the bottom sheet.
          // Without this delay, clicking on the marker would trigger another bottom sheet to open.
          Future.delayed(Duration(milliseconds: 250), () {
            _dumpCardOpen = false;
          });
        });
      });
    }
  }

  void setStateIfMounted(VoidCallback fn) {
    if (mounted) {
      setState(fn);
    }
  }

  Widget _buildMyLocationButton() {
    return Positioned(
      bottom: 90,
      right: 20,
      child: FloatingActionButton(
        backgroundColor: Theme.of(context).appColors.darkGreen,
        shape: CircleBorder(),
        onPressed: () {
          _snapToUserPosition();
        },
        child: Icon(Icons.my_location,
            color: Theme.of(context).appColors.greenishWhite),
      ),
    );
  }
}
